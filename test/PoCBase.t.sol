// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {PoCBase} from "poc-kit/PoCBase.sol";
import {MockERC20} from "poc-kit/utils/MockERC20.sol";

/// @notice Unit tests for the PoCBase helpers themselves.
contract PoCBaseTest is PoCBase {
    MockERC20 internal token;

    function setUp() public {
        token = new MockERC20("Test", "TST", 18);
    }

    function test_actorsAreDistinctAndLabelled() public view {
        assertTrue(attacker != victim && victim != alice && alice != bob && attacker != bob);
    }

    function test_deltaTracksNativeGainAndLoss() public {
        fund(NATIVE, alice, 5 ether);
        snapshot(NATIVE, alice);
        snapshot(NATIVE, bob);

        vm.prank(alice);
        (bool ok,) = bob.call{value: 2 ether}("");
        assertTrue(ok);

        assertEq(delta(NATIVE, alice), -2 ether);
        assertEq(delta(NATIVE, bob), 2 ether);
        assertGainAtLeast(NATIVE, bob, 2 ether);
        assertLossAtLeast(NATIVE, alice, 2 ether);
    }

    function test_deltaTracksErc20() public {
        fund(address(token), alice, 100e18);
        snapshot(address(token), alice);
        vm.prank(alice);
        require(token.transfer(bob, 40e18), "transfer failed");
        assertEq(delta(address(token), alice), -40e18);
    }

    function test_deltaWithoutSnapshotReverts() public {
        vm.expectRevert(bytes("PoCBase: no snapshot"));
        this.externalDelta(address(token), makeAddr("carol"));
    }

    function externalDelta(address t, address a) external view returns (int256) {
        return delta(t, a);
    }
}
