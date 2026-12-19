// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {MockERC20} from "../../utils/MockERC20.sol";

/// @title NaiveVault (VULNERABLE)
/// @notice Share-based vault that prices shares from its raw token balance.
///         The first depositor can mint 1 share, donate tokens directly to the
///         vault, and make the next deposit round down to zero shares.
/// @custom:vulnerability ERC-4626 first-depositor / share inflation attack.
contract NaiveVault {
    MockERC20 public immutable asset;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;

    constructor(MockERC20 asset_) {
        asset = asset_;
    }

    /// @dev BUG: uses `asset.balanceOf(this)`, which anyone can inflate by donation.
    function totalAssets() public view returns (uint256) {
        return asset.balanceOf(address(this));
    }

    function convertToShares(uint256 assets) public view returns (uint256) {
        uint256 supply = totalSupply;
        return supply == 0 ? assets : (assets * supply) / totalAssets(); // rounds down
    }

    function convertToAssets(uint256 shares) public view returns (uint256) {
        uint256 supply = totalSupply;
        return supply == 0 ? shares : (shares * totalAssets()) / supply;
    }

    function deposit(uint256 assets) external returns (uint256 shares) {
        shares = convertToShares(assets); // computed before the transfer
        // BUG: no check that shares > 0; the depositor's tokens are taken for nothing.
        require(asset.transferFrom(msg.sender, address(this), assets), "token transfer failed");
        totalSupply += shares;
        balanceOf[msg.sender] += shares;
    }

    function redeem(uint256 shares) external returns (uint256 assets) {
        assets = convertToAssets(shares);
        balanceOf[msg.sender] -= shares;
        totalSupply -= shares;
        require(asset.transfer(msg.sender, assets), "token transfer failed");
    }
}
