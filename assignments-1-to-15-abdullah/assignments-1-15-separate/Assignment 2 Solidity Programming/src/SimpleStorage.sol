// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SimpleStorage (Assignment 2)
/// @notice Ek value store karta hai, user usay update kar sakta hai, aur har
///         update par event emit hota hai.
contract SimpleStorage {
    /// @notice Blockchain par store shuda value.
    uint256 public storedValue;

    /// @notice Jab value badlay to ye event emit hota hai.
    /// @param oldValue Purani value.
    /// @param newValue Nayi value.
    /// @param updatedBy Kis address ne update kiya.
    event ValueUpdated(uint256 oldValue, uint256 newValue, address indexed updatedBy);

    /// @notice Value update karo. Ye ek transaction hai: state badalti hai,
    ///         is liye gas lagti hai aur block mein shamil hona parta hai.
    /// @param newValue Nayi value jo store karni hai.
    function setValue(uint256 newValue) external {
        uint256 oldValue = storedValue;
        storedValue = newValue;
        emit ValueUpdated(oldValue, newValue, msg.sender);
    }

    /// @notice Value parho. Ye sirf state parhna hai: koi transaction nahi,
    ///         koi gas nahi, jawab foran mil jata hai.
    /// @return Store shuda value.
    function getValue() external view returns (uint256) {
        return storedValue;
    }
}
