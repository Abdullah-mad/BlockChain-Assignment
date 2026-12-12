// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IVRFCoordinatorV2Plus} from "./Lottery.sol";

/// @notice Woh callback jo VRF coordinator consumer (Lottery) par call karta hai.
interface IVRFConsumer {
    function rawFulfillRandomWords(uint256 requestId, uint256[] calldata randomWords) external;
}

/// @title MockUSDC
/// @notice Tests ke liye simple ERC-20 token, asal USDC ki tarah 6 decimals.
/// @dev mint() sirf tests/local use ke liye hai; asal USDC mein aisi open
///      mint nahi hoti.
contract MockUSDC {
    string public name = "Mock USD Coin";
    string public symbol = "USDC";
    uint8 public decimals = 6;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    error MockUSDC__InsufficientBalance();
    error MockUSDC__InsufficientAllowance();
    error MockUSDC__ZeroAddress();

    function mint(address to, uint256 amount) external {
        if (to == address(0)) revert MockUSDC__ZeroAddress();
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        if (allowed < amount) revert MockUSDC__InsufficientAllowance();
        if (allowed != type(uint256).max) {
            allowance[from][msg.sender] = allowed - amount;
        }
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        if (to == address(0)) revert MockUSDC__ZeroAddress();
        if (balanceOf[from] < amount) revert MockUSDC__InsufficientBalance();
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}

/// @title MockVRFCoordinator
/// @notice Tests ke liye Chainlink VRF coordinator ka mock.
/// @dev requestRandomWords request save kar ke requestId deta hai. Test phir
///      fulfillRandomWords se apni marzi ka random word bhej kar Lottery ka
///      callback chala sakta hai, bilkul jaise asal coordinator karta hai.
contract MockVRFCoordinator is IVRFCoordinatorV2Plus {
    uint256 public lastRequestId;
    address public lastConsumer;
    bytes32 public lastKeyHash;
    uint256 public lastSubId;
    uint32 public lastNumWords;

    mapping(uint256 => address) public requestConsumer;

    event RandomWordsRequested(uint256 indexed requestId, address indexed consumer, uint256 subId);
    event RandomWordsFulfilled(uint256 indexed requestId, address indexed consumer, uint256 randomWord);

    function requestRandomWords(RandomWordsRequest calldata request) external returns (uint256 requestId) {
        requestId = lastRequestId + 1;
        lastRequestId = requestId;
        lastConsumer = msg.sender;
        lastKeyHash = request.keyHash;
        lastSubId = request.subId;
        lastNumWords = request.numWords;
        requestConsumer[requestId] = msg.sender;
        emit RandomWordsRequested(requestId, msg.sender, request.subId);
    }

    /// @notice Test helper: diye gaye random word ke saath consumer ko fulfill karo.
    function fulfillRandomWords(uint256 requestId, address consumer, uint256 randomWord) external {
        uint256[] memory randomWords = new uint256[](1);
        randomWords[0] = randomWord;
        emit RandomWordsFulfilled(requestId, consumer, randomWord);
        IVRFConsumer(consumer).rawFulfillRandomWords(requestId, randomWords);
    }
}
