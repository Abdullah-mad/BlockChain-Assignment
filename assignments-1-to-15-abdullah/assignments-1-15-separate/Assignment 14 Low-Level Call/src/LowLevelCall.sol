// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Low-Level Call (Assignment 14) - Contract B (target)
/// @notice Ye woh contract hai jisay Contract A low-level call() se bulata hai.
contract ContractB {
    uint256 public value;
    address public lastCaller;

    event ValueSet(uint256 newValue, address caller);

    error AlwaysReverts();

    /// @notice Value set karo aur dugni value wapas bhejo (returned data check karne ke liye).
    function setValue(uint256 newValue) external returns (uint256) {
        value = newValue;
        lastCaller = msg.sender;
        emit ValueSet(newValue, msg.sender);
        return newValue * 2;
    }

    /// @notice Hamesha revert honay wala function, taake failing call test ho sake.
    function alwaysReverts() external pure returns (uint256) {
        revert AlwaysReverts();
    }
}

/// @title Low-Level Call (Assignment 14) - Contract A (caller)
/// @notice Contract A, Contract B ko low-level call() se bulata hai, success
///         flag check karta hai aur returned data decode karta hai.
contract ContractA {
    address public target;

    event CallResult(bool success, uint256 returnedValue);

    error ZeroAddress();

    constructor(address _target) {
        if (_target == address(0)) revert ZeroAddress();
        target = _target;
    }

    /// @notice B.setValue(newValue) ko call() se bulana.
    /// @return success call kamyab hui ya nahi
    /// @return returnedValue B ne jo data wapas bheja, decode kar ke
    function callSetValue(uint256 newValue) external returns (bool success, uint256 returnedValue) {
        // forge-lint: disable-next-line(low-level-calls)
        (bool ok, bytes memory data) =
            target.call(abi.encodeWithSignature("setValue(uint256)", newValue));
        success = ok;
        if (ok && data.length >= 32) {
            returnedValue = abi.decode(data, (uint256));
        }
        // forge-lint: disable-next-line(reentrancy-events)
        emit CallResult(success, returnedValue);
    }

    /// @notice B ke revert honay walay function ko call() se bulana.
    /// @dev call() revert nahi karta; sirf success = false milta hai aur
    ///      returned data mein revert ki wajah hoti hai.
    function callFailingFunction() external returns (bool success, bytes memory returnedData) {
        // forge-lint: disable-next-line(low-level-calls)
        (bool ok, bytes memory data) = target.call(abi.encodeWithSignature("alwaysReverts()"));
        success = ok;
        returnedData = data;
        // forge-lint: disable-next-line(reentrancy-events)
        emit CallResult(success, 0);
    }

    /// @notice Koi bhi calldata B ko bhejna (generic low-level call).
    function callTarget(bytes calldata payload)
        external
        returns (bool success, bytes memory returnedData)
    {
        // forge-lint: disable-next-line(low-level-calls)
        (bool ok, bytes memory data) = target.call(payload);
        return (ok, data);
    }
}
