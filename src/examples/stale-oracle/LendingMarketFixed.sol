// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {LendingMarket} from "./LendingMarket.sol";
import {MockERC20} from "../../utils/MockERC20.sol";
import {MockAggregator} from "../../utils/MockAggregator.sol";

/// @title LendingMarketFixed
/// @notice Rejects prices that are stale, non-positive, or from an incomplete round.
///         Borrowing halts until the feed recovers instead of using bad data.
contract LendingMarketFixed is LendingMarket {
    uint256 public immutable maxPriceAge;

    error StalePrice(uint256 updatedAt);
    error InvalidPrice(int256 answer);

    constructor(MockERC20 collateral_, MockERC20 stable_, MockAggregator feed_, uint256 maxPriceAge_)
        LendingMarket(collateral_, stable_, feed_)
    {
        maxPriceAge = maxPriceAge_;
    }

    function price() public view override returns (uint256) {
        (uint80 roundId, int256 answer,, uint256 updatedAt, uint80 answeredInRound) = feed.latestRoundData();
        if (answer <= 0) revert InvalidPrice(answer);
        if (updatedAt == 0 || answeredInRound < roundId) revert StalePrice(updatedAt);
        if (block.timestamp - updatedAt > maxPriceAge) revert StalePrice(updatedAt);
        // forge-lint: disable-next-line(unsafe-typecast)
        return uint256(answer);
    }
}
