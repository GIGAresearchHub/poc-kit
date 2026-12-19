// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {PoCBase} from "poc-kit/PoCBase.sol";

interface IWETH {
    function deposit() external payable;
    function withdraw(uint256) external;
    function balanceOf(address) external view returns (uint256);
}

/// @notice Template for a mainnet-fork PoC. Skips cleanly when MAINNET_RPC_URL is unset,
///         so CI stays green without secrets.
/// @dev Run with: MAINNET_RPC_URL=<url> forge test --match-contract ForkExample -vvv
contract ForkExampleTest is PoCBase {
    IWETH internal constant WETH = IWETH(0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2);
    uint256 internal constant FORK_BLOCK = 21_000_000; // pin the block for reproducibility

    function setUp() public {
        forkOrSkip("MAINNET_RPC_URL", FORK_BLOCK);
    }

    function test_fork_wrapAndUnwrapWeth() public {
        fund(NATIVE, attacker, 1 ether);
        snapshot(address(WETH), attacker);

        vm.prank(attacker);
        WETH.deposit{value: 1 ether}();

        logDelta("attacker", address(WETH), attacker);
        assertGainAtLeast(address(WETH), attacker, 1 ether);
    }
}
