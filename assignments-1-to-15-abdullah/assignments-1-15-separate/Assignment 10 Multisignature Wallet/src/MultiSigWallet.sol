// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title MultiSigWallet
/// @notice Teen owners wala wallet jismein payment bhejne ke liye
///         do alag owners ki approval lazmi hai (2-of-3 multisig).
contract MultiSigWallet {
    /// @notice Payment ke liye zaroori approvals ki tadaad.
    uint256 public constant requiredApprovals = 2;

    /// @notice Teen owners ke addresses.
    address[] public owners;

    /// @notice Kisi address ke owner hone ki jaanch.
    mapping(address => bool) public isOwner;

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 numApprovals;
    }

    /// @notice Saari submitted transactions.
    Transaction[] public transactions;

    /// @notice txId => owner => kya is owner ne approve kiya hai?
    mapping(uint256 => mapping(address => bool)) public isApproved;

    event Deposit(address indexed sender, uint256 amount, uint256 balance);
    event SubmitTransaction(
        address indexed owner, uint256 indexed txId, address indexed to, uint256 value, bytes data
    );
    event ApproveTransaction(address indexed owner, uint256 indexed txId);
    event RevokeApproval(address indexed owner, uint256 indexed txId);
    event ExecuteTransaction(address indexed owner, uint256 indexed txId);

    modifier onlyOwner() {
        require(isOwner[msg.sender], "MultiSigWallet: not owner");
        _;
    }

    modifier txExists(uint256 txId) {
        require(txId < transactions.length, "MultiSigWallet: tx does not exist");
        _;
    }

    modifier notExecuted(uint256 txId) {
        require(!transactions[txId].executed, "MultiSigWallet: tx already executed");
        _;
    }

    /// @param _owners Teen owners ke addresses. Teeno non-zero aur alag hone chahiye.
    constructor(address[3] memory _owners) {
        require(_owners[0] != address(0), "MultiSigWallet: zero address owner");
        require(_owners[1] != address(0), "MultiSigWallet: zero address owner");
        require(_owners[2] != address(0), "MultiSigWallet: zero address owner");
        require(_owners[0] != _owners[1], "MultiSigWallet: duplicate owner");
        require(_owners[0] != _owners[2], "MultiSigWallet: duplicate owner");
        require(_owners[1] != _owners[2], "MultiSigWallet: duplicate owner");

        isOwner[_owners[0]] = true;
        isOwner[_owners[1]] = true;
        isOwner[_owners[2]] = true;
        owners.push(_owners[0]);
        owners.push(_owners[1]);
        owners.push(_owners[2]);
    }

    /// @notice Wallet mein ETH receive karna.
    receive() external payable {
        emit Deposit(msg.sender, msg.value, address(this).balance);
    }

    /// @notice Nai payment transaction submit karo. Sirf owner kar sakta hai.
    /// @param to Recipient ka address.
    /// @param value Bhejne wali ETH ki miqdaar (wei mein).
    /// @param data Optional call data (khaali bhi ho sakta hai).
    function submitTransaction(address to, uint256 value, bytes calldata data) external onlyOwner {
        require(to != address(0), "MultiSigWallet: zero address recipient");
        uint256 txId = transactions.length;
        transactions.push(Transaction({to: to, value: value, data: data, executed: false, numApprovals: 0}));
        emit SubmitTransaction(msg.sender, txId, to, value, data);
    }

    /// @notice Kisi transaction ko approve karo. Har owner sirf ek dafa approve kar sakta hai.
    function approveTransaction(uint256 txId) external onlyOwner txExists(txId) notExecuted(txId) {
        require(!isApproved[txId][msg.sender], "MultiSigWallet: already approved");
        // forge-lint: disable-next-line(missing-events-access-control)
        isApproved[txId][msg.sender] = true;
        transactions[txId].numApprovals += 1;
        emit ApproveTransaction(msg.sender, txId);
    }

    /// @notice Apni di hui approval wapas lo (execute hone se pehle).
    function revokeApproval(uint256 txId) external onlyOwner txExists(txId) notExecuted(txId) {
        require(isApproved[txId][msg.sender], "MultiSigWallet: not approved");
        // forge-lint: disable-next-line(missing-events-access-control)
        isApproved[txId][msg.sender] = false;
        transactions[txId].numApprovals -= 1;
        emit RevokeApproval(msg.sender, txId);
    }

    /// @notice Approved transaction execute karo.
    /// @dev Kam az kam 2 approvals lazmi hain. Ek approval kaafi nahi hai.
    ///      Transaction ko external call se PEHLE executed mark kiya jata hai,
    ///      is liye ek payment sirf ek hi dafa execute ho sakti hai
    ///      (replay protection).
    function executeTransaction(uint256 txId) external onlyOwner txExists(txId) notExecuted(txId) {
        Transaction storage transaction = transactions[txId];
        require(
            transaction.numApprovals >= requiredApprovals,
            "MultiSigWallet: insufficient approvals"
        );

        // Replay protection: call se pehle executed mark karo.
        transaction.executed = true;

        // forge-lint: disable-next-line(arbitrary-send-eth)
        (bool success,) = transaction.to.call{value: transaction.value}(transaction.data);
        require(success, "MultiSigWallet: transaction failed");

        // forge-lint: disable-next-line(reentrancy-events)
        emit ExecuteTransaction(msg.sender, txId);
    }

    /// @notice Kul submitted transactions ki tadaad.
    function getTransactionCount() external view returns (uint256) {
        return transactions.length;
    }

    /// @notice Ek transaction ki tafseel parho.
    function getTransaction(uint256 txId)
        external
        view
        returns (address to, uint256 value, bytes memory data, bool executed, uint256 numApprovals)
    {
        require(txId < transactions.length, "MultiSigWallet: tx does not exist");
        Transaction storage transaction = transactions[txId];
        return (transaction.to, transaction.value, transaction.data, transaction.executed, transaction.numApprovals);
    }

    /// @notice Owners ki list parho.
    function getOwners() external view returns (address[] memory) {
        return owners;
    }
}
