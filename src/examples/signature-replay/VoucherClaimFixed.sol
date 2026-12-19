// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {MockERC20} from "../../utils/MockERC20.sol";

/// @title VoucherClaimFixed
/// @notice EIP-712 typed vouchers bound to this contract and chain, with a
///         per-recipient nonce, an expiry, and rejection of malleable or
///         zero-address signatures.
contract VoucherClaimFixed {
    MockERC20 public immutable token;
    address public immutable signer;

    bytes32 public constant VOUCHER_TYPEHASH =
        keccak256("Voucher(address to,uint256 amount,uint256 nonce,uint256 deadline)");
    bytes32 private immutable _domainSeparator;
    uint256 private immutable _chainId;

    mapping(address => uint256) public nonces;

    error Expired();
    error BadSignature();

    constructor(MockERC20 token_, address signer_) {
        token = token_;
        signer = signer_;
        _chainId = block.chainid;
        _domainSeparator = _buildDomainSeparator();
    }

    function domainSeparator() public view returns (bytes32) {
        // Recompute after a chain fork so signatures cannot be replayed across chains.
        return block.chainid == _chainId ? _domainSeparator : _buildDomainSeparator();
    }

    function digest(address to, uint256 amount, uint256 nonce, uint256 deadline) public view returns (bytes32) {
        bytes32 structHash = keccak256(abi.encode(VOUCHER_TYPEHASH, to, amount, nonce, deadline));
        return keccak256(abi.encodePacked("\x19\x01", domainSeparator(), structHash));
    }

    function claim(address to, uint256 amount, uint256 deadline, uint8 v, bytes32 r, bytes32 s) external {
        if (block.timestamp > deadline) revert Expired();
        // Reject the upper half of s to block signature malleability (EIP-2).
        if (uint256(s) > 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0) revert BadSignature();

        uint256 nonce = nonces[to]++;
        address recovered = ecrecover(digest(to, amount, nonce, deadline), v, r, s);
        if (recovered == address(0) || recovered != signer) revert BadSignature();

        require(token.transfer(to, amount), "token transfer failed");
    }

    function _buildDomainSeparator() private view returns (bytes32) {
        return keccak256(
            abi.encode(
                keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"),
                keccak256("VoucherClaim"),
                keccak256("1"),
                block.chainid,
                address(this)
            )
        );
    }
}
