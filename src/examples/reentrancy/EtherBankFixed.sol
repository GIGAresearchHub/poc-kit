// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title EtherBankFixed
/// @notice Same interface as `EtherBank`, fixed with Checks-Effects-Interactions
///         and a reentrancy lock (defence in depth).
contract EtherBankFixed {
    mapping(address => uint256) public balances;
    uint256 private _locked = 1;

    modifier nonReentrant() {
        require(_locked == 1, "reentrant call");
        _locked = 2;
        _;
        _locked = 1;
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external nonReentrant {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "nothing to withdraw");

        balances[msg.sender] = 0; // effect before interaction

        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
    }
}
