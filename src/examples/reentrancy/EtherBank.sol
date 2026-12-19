// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title EtherBank (VULNERABLE)
/// @notice Educational example. Sends ETH before updating the balance, so a
///         receiving contract can re-enter `withdraw` and drain other deposits.
/// @custom:vulnerability Reentrancy (SWC-107). Checks-Effects-Interactions violated.
contract EtherBank {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "nothing to withdraw");

        // BUG: external call happens before the state update below.
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");

        balances[msg.sender] = 0;
    }
}
