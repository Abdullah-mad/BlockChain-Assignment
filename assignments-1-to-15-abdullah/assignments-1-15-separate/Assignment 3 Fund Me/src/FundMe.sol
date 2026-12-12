// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title FundMe (Assignment 3)
/// @notice Log ETH contribute karte hain, contract har address ki contribution
///         record karta hai, aur sirf owner saari raqam withdraw kar sakta hai.
contract FundMe {
    /// @notice Contract ka owner (deploy karne wala).
    address public immutable owner;

    /// @notice Har address ne total kitna ETH diya.
    mapping(address => uint256) public contributions;

    /// @notice Contribution dene walon ki list (withdraw par record saaf karne ke liye).
    address[] public contributors;

    event Funded(address indexed contributor, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    error NotOwner();
    error ZeroContribution();
    error NothingToWithdraw();
    error WithdrawFailed();

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    /// @notice ETH contribute karo. Saath bheji gayi raqam msg.value mein aati hai.
    function fund() public payable {
        if (msg.value == 0) revert ZeroContribution();
        if (contributions[msg.sender] == 0) {
            contributors.push(msg.sender);
        }
        contributions[msg.sender] += msg.value;
        emit Funded(msg.sender, msg.value);
    }

    /// @notice Koi seedha contract ko ETH bhejay to wo bhi contribution ban jati hai.
    receive() external payable {
        fund();
    }

    /// @notice Saari raqam owner ko bhej do. Sirf owner ye kar sakta hai.
    function withdraw() external onlyOwner {
        uint256 amount = address(this).balance;
        if (amount == 0) revert NothingToWithdraw();

        // Pehle record saaf karo, phir paisa bhejo (checks-effects-interactions).
        for (uint256 i = 0; i < contributors.length; i++) {
            contributions[contributors[i]] = 0;
        }
        delete contributors;

        emit Withdrawn(owner, amount);
        (bool success,) = owner.call{value: amount}("");
        if (!success) revert WithdrawFailed();
    }

    /// @notice Contract mein is waqt total kitna ETH hai.
    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }

    /// @notice Kitnay logon ne contribution di hai.
    function getContributorCount() external view returns (uint256) {
        return contributors.length;
    }
}
