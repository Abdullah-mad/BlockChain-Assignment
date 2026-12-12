// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Delegatecall (Assignment 15) - Logic contract (Contract B)
/// @notice Ye code hai jo delegatecall se chalaya jayega.
/// @dev Storage layout: slot 0 = value, slot 1 = lastSender.
///      CallerContract ka layout bilkul yahi hona chahiye.
contract LogicContract {
    uint256 public value; // slot 0
    address public lastSender; // slot 1

    event ValueSet(uint256 newValue, address sender);

    function setValue(uint256 newValue) external returns (uint256) {
        value = newValue;
        lastSender = msg.sender;
        emit ValueSet(newValue, msg.sender);
        return newValue;
    }
}

/// @title Delegatecall (Assignment 15) - Caller contract (Contract A)
/// @notice Contract A, LogicContract (B) ka code delegatecall se chalata hai.
///         Code B ka hai, lekin storage A ki badalti hai aur msg.sender
///         asal caller hi rehta hai.
/// @dev Storage layout B se match karta hai: slot 0 = value, slot 1 = lastSender.
///      `logic` us ke baad slot 2 par hai.
contract CallerContract {
    // forge-lint: disable-next-line(uninitialized-state)
    uint256 public value; // slot 0 (LogicContract se match)
    // forge-lint: disable-next-line(uninitialized-state)
    address public lastSender; // slot 1 (LogicContract se match)
    address public logic; // slot 2

    event DelegateCallResult(bool success, uint256 newValue);

    error DelegateCallFailed();

    error ZeroAddress();

    constructor(address _logic) {
        if (_logic == address(0)) revert ZeroAddress();
        logic = _logic;
    }

    /// @notice B ka setValue code A ki storage par chalana.
    function setValueViaDelegatecall(uint256 newValue) external returns (bool success) {
        (bool ok, bytes memory data) =
            // forge-lint: disable-next-line(controlled-delegatecall)
            logic.delegatecall(abi.encodeWithSignature("setValue(uint256)", newValue));
        if (!ok) revert DelegateCallFailed();
        success = ok;
        uint256 returned = data.length >= 32 ? abi.decode(data, (uint256)) : 0;
        // forge-lint: disable-next-line(reentrancy-events)
        emit DelegateCallResult(success, returned);
    }
}
