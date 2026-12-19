// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {MockERC20} from "../../utils/MockERC20.sol";
import {MockAggregator} from "../../utils/MockAggregator.sol";

/// @title LendingMarket (VULNERABLE)
/// @notice Lets users borrow stablecoins against collateral priced by a
///         Chainlink-style feed. It trusts whatever the feed last reported,
///         so when the feed stops updating during a crash, borrowers can take
///         loans against collateral at its old, higher price.
/// @custom:vulnerability Stale / unchecked oracle data.
contract LendingMarket {
    MockERC20 public immutable collateral; // 18 decimals
    MockERC20 public immutable stable; // 18 decimals
    MockAggregator public immutable feed; // 8 decimals, USD per collateral unit

    uint256 public constant LTV_BPS = 7_500; // 75%
    mapping(address => uint256) public collateralOf;
    mapping(address => uint256) public debtOf;

    constructor(MockERC20 collateral_, MockERC20 stable_, MockAggregator feed_) {
        collateral = collateral_;
        stable = stable_;
        feed = feed_;
    }

    function depositCollateral(uint256 amount) external {
        require(collateral.transferFrom(msg.sender, address(this), amount), "token transfer failed");
        collateralOf[msg.sender] += amount;
    }

    function borrow(uint256 amount) external {
        debtOf[msg.sender] += amount;
        require(debtOf[msg.sender] <= maxBorrow(msg.sender), "insufficient collateral");
        require(stable.transfer(msg.sender, amount), "token transfer failed");
    }

    function maxBorrow(address user) public view returns (uint256) {
        return collateralOf[user] * price() * LTV_BPS / (1e8 * 10_000);
    }

    /// @dev BUG: no staleness check, no sign check, no round completeness check.
    function price() public view virtual returns (uint256) {
        (, int256 answer,,,) = feed.latestRoundData();
        // forge-lint: disable-next-line(unsafe-typecast)
        return uint256(answer);
    }
}
