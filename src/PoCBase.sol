// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test, console2} from "forge-std/Test.sol";

interface IERC20Balance {
    function balanceOf(address) external view returns (uint256);
    function decimals() external view returns (uint8);
    function symbol() external view returns (string memory);
}

/// @title PoCBase
/// @notice Base contract for runnable bug bounty proofs of concept.
/// @dev Inherit from this instead of `forge-std/Test.sol`. It adds:
///      - labelled actors (`attacker`, `victim`, `alice`, `bob`),
///      - optional fork setup driven by environment variables,
///      - balance snapshots and deltas for ERC-20 tokens and native ETH,
///      - profit assertions and readable console output for reports.
///      Native ETH is addressed as `NATIVE` (address(0)) everywhere.
abstract contract PoCBase is Test {
    address internal constant NATIVE = address(0);

    address internal attacker = makeAddr("attacker");
    address internal victim = makeAddr("victim");
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    /// @dev token => account => balance at the last `snapshot` call.
    mapping(address => mapping(address => uint256)) private _snapshots;
    mapping(address => mapping(address => bool)) private _hasSnapshot;

    // ---------------------------------------------------------------------
    // Forking
    // ---------------------------------------------------------------------

    /// @notice Select a fork when the RPC env var is set; skip the test otherwise.
    /// @param rpcEnv Name of the env var holding the RPC URL, e.g. "MAINNET_RPC_URL".
    /// @param blockNumber Block to pin. Pin a block so the PoC is reproducible for triagers.
    /// @return forkId The id of the created fork.
    function forkOrSkip(string memory rpcEnv, uint256 blockNumber) internal returns (uint256 forkId) {
        string memory url = vm.envOr(rpcEnv, string(""));
        if (bytes(url).length == 0) {
            console2.log("[skip] env var not set:", rpcEnv);
            vm.skip(true);
        }
        forkId = vm.createSelectFork(url, blockNumber);
        console2.log("[fork] chainid:", block.chainid, "block:", block.number);
    }

    // ---------------------------------------------------------------------
    // Balances
    // ---------------------------------------------------------------------

    /// @notice Balance of `account` in `token`, where `NATIVE` means ETH.
    function balanceOf(address token, address account) internal view returns (uint256) {
        return token == NATIVE ? account.balance : IERC20Balance(token).balanceOf(account);
    }

    /// @notice Record the current balance so `delta` can report the change later.
    function snapshot(address token, address account) internal {
        _snapshots[token][account] = balanceOf(token, account);
        _hasSnapshot[token][account] = true;
    }

    /// @notice Signed change in balance since the last `snapshot`.
    function delta(address token, address account) internal view returns (int256) {
        require(_hasSnapshot[token][account], "PoCBase: no snapshot");
        // forge-lint: disable-next-line(unsafe-typecast)
        return int256(balanceOf(token, account)) - int256(_snapshots[token][account]);
    }

    /// @notice Assert that `account` gained at least `minGain` of `token` since its snapshot.
    function assertGainAtLeast(address token, address account, uint256 minGain) internal view {
        int256 d = delta(token, account);
        // forge-lint: disable-next-line(unsafe-typecast)
        assertGe(d, int256(minGain), "PoCBase: gain below expected minimum");
    }

    /// @notice Assert that `account` lost at least `minLoss` of `token` since its snapshot.
    function assertLossAtLeast(address token, address account, uint256 minLoss) internal view {
        int256 d = delta(token, account);
        // forge-lint: disable-next-line(unsafe-typecast)
        assertLe(d, -int256(minLoss), "PoCBase: loss below expected minimum");
    }

    /// @notice Print a one-line summary of a balance change. Useful to paste into reports.
    function logDelta(string memory label, address token, address account) internal view {
        int256 d = delta(token, account);
        string memory sym = token == NATIVE ? "ETH" : _symbol(token);
        console2.log(string.concat("[delta] ", label, " (", sym, "):"), d);
    }

    // ---------------------------------------------------------------------
    // Funding
    // ---------------------------------------------------------------------

    /// @notice Give `account` exactly `amount` of `token` (or ETH for `NATIVE`).
    /// @dev Uses forge-std `deal`, which works for standard ERC-20 storage layouts.
    function fund(address token, address account, uint256 amount) internal {
        if (token == NATIVE) vm.deal(account, amount);
        else deal(token, account, amount);
    }

    function _symbol(address token) private view returns (string memory) {
        try IERC20Balance(token).symbol() returns (string memory s) {
            return s;
        } catch {
            return "TOKEN";
        }
    }
}
