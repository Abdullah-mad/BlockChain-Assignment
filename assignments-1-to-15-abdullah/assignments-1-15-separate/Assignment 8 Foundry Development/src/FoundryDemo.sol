// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title FoundryDemo
/// @notice Assignment 8: Foundry development, testing aur deployment ki practice ke liye chhota sa contract.
/// @dev Owner deployer hota hai. Sirf owner number update kar sakta hai.
contract FoundryDemo {
    address public owner;
    uint256 public number;

    event NumberUpdated(uint256 oldValue, uint256 newValue);

    error NotOwner();

    modifier onlyOwner() {
        if (msg.sender != owner) {
            revert NotOwner();
        }
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Number update karo. Sirf owner ye call kar sakta hai.
    /// @param newNumber Nayi value jo store karni hai.
    function setNumber(uint256 newNumber) external onlyOwner {
        uint256 oldValue = number;
        number = newNumber;
        emit NumberUpdated(oldValue, newNumber);
    }

    /// @notice Stored number read karo. Ye view function hai, state change nahi karta.
    function getNumber() external view returns (uint256) {
        return number;
    }
}
