// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ClassToken (Assignment 4) - ERC-20 fungible token
/// @notice Class Token (CLT): har token ek jaisa hai (fungible). Transfer,
///         approve aur transferFrom ke saath mukammal ERC-20 behaviour.
contract ClassToken {
    string public name = "Class Token";
    string public symbol = "CLT";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    /// @notice Har address ke paas kitnay tokens hain.
    mapping(address => uint256) public balanceOf;

    /// @notice Kis ne kis ko kitnay tokens kharch karne ki ijazat di hai.
    ///         allowance[owner][spender] = amount
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    error InsufficientBalance();
    error InsufficientAllowance();
    error InvalidAddress();

    /// @notice Deploy par 1000 CLT deploy karne walay ko miltay hain.
    constructor() {
        totalSupply = 1000 ether;
        balanceOf[msg.sender] = totalSupply;
        emit Transfer(address(0), msg.sender, totalSupply);
    }

    /// @notice Apnay tokens kisi aur ko bhejo.
    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    /// @notice Kisi address ko ijazat do ke wo tumharay tokens mein se
    ///         `amount` tak kharch kar sakay.
    // forge-lint: disable-next-item(missing-events-access-control)
    function approve(address spender, uint256 amount) external returns (bool) {
        if (spender == address(0)) revert InvalidAddress();
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    /// @notice Ijazat ki bunyaad par kisi aur ke tokens bhejo. Ijazat se
    ///         zyada kharch karne ki koshish revert ho jati hai.
    // forge-lint: disable-next-item(missing-events-access-control)
    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        if (allowed < amount) revert InsufficientAllowance();
        allowance[from][msg.sender] = allowed - amount;
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        if (to == address(0)) revert InvalidAddress();
        if (balanceOf[from] < amount) revert InsufficientBalance();
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}
