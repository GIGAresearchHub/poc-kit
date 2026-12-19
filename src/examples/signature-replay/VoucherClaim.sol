// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {MockERC20} from "../../utils/MockERC20.sol";

/// @title VoucherClaim (VULNERABLE)
/// @notice Pays out signed vouchers. The signed message has no nonce, no
///         contract address and no chain id, so one voucher can be claimed
///         again and again, and on every chain or deployment that trusts the
///         same signer.
/// @custom:vulnerability Signature replay (SWC-121), missing domain separation.
contract VoucherClaim {
    MockERC20 public immutable token;
    address public immutable signer;

    constructor(MockERC20 token_, address signer_) {
        token = token_;
        signer = signer_;
    }

    function claim(address to, uint256 amount, uint8 v, bytes32 r, bytes32 s) external {
        // BUG: nothing binds the digest to this contract, this chain or a single use.
        bytes32 digest = keccak256(abi.encodePacked(to, amount));
        require(ecrecover(digest, v, r, s) == signer, "bad signature");
        require(token.transfer(to, amount), "token transfer failed");
    }
}
