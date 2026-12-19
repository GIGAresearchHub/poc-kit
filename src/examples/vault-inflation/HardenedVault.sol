// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {MockERC20} from "../../utils/MockERC20.sol";

/// @title HardenedVault
/// @notice Fixes the inflation attack two ways:
///         1. Internal accounting (`_totalAssets`) ignores direct donations.
///         2. Virtual shares and assets (as in OpenZeppelin ERC4626) make the
///            attack unprofitable even if accounting were donation-sensitive.
///         It also rejects deposits that would mint zero shares.
contract HardenedVault {
    MockERC20 public immutable asset;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;

    uint256 private _totalAssets;
    uint256 private constant VIRTUAL_SHARES = 1e6;
    uint256 private constant VIRTUAL_ASSETS = 1;

    error ZeroShares();

    constructor(MockERC20 asset_) {
        asset = asset_;
    }

    function totalAssets() public view returns (uint256) {
        return _totalAssets;
    }

    function convertToShares(uint256 assets) public view returns (uint256) {
        return (assets * (totalSupply + VIRTUAL_SHARES)) / (_totalAssets + VIRTUAL_ASSETS);
    }

    function convertToAssets(uint256 shares) public view returns (uint256) {
        return (shares * (_totalAssets + VIRTUAL_ASSETS)) / (totalSupply + VIRTUAL_SHARES);
    }

    function deposit(uint256 assets) external returns (uint256 shares) {
        shares = convertToShares(assets);
        if (shares == 0) revert ZeroShares();
        require(asset.transferFrom(msg.sender, address(this), assets), "token transfer failed");
        _totalAssets += assets;
        totalSupply += shares;
        balanceOf[msg.sender] += shares;
    }

    function redeem(uint256 shares) external returns (uint256 assets) {
        assets = convertToAssets(shares);
        balanceOf[msg.sender] -= shares;
        totalSupply -= shares;
        _totalAssets -= assets;
        require(asset.transfer(msg.sender, assets), "token transfer failed");
    }
}
