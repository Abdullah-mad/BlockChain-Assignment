// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

interface IClassNFT {
    function mint(address to, string memory uri) external returns (uint256);
}

/// @title NFT Marketplace
/// @notice A buyer approves 5 CLT, pays the marketplace, and receives a newly minted NFT.
contract NFTMarketplace {
    address public owner;
    IERC20 public paymentToken;
    IClassNFT public nft;

    /// @notice Price of one NFT: 5 CLT (CLT has 18 decimals).
    uint256 public constant PRICE = 5 * 10 ** 18;

    event NFTPurchased(address indexed buyer, uint256 indexed tokenId, uint256 price);
    event PaymentsWithdrawn(address indexed owner, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor(address tokenAddress, address nftAddress) {
        require(tokenAddress != address(0), "Zero token address");
        require(nftAddress != address(0), "Zero NFT address");

        owner = msg.sender;
        paymentToken = IERC20(tokenAddress);
        nft = IClassNFT(nftAddress);
    }

    /// @notice Returns the NFT price in CLT's smallest unit.
    function price() external pure returns (uint256) {
        return PRICE;
    }

    /// @notice Buy one NFT. The buyer must first approve this contract to spend 5 CLT.
    /// @param uri Metadata URI stored for the newly minted NFT.
    /// @return tokenId The ID of the newly minted NFT.
    function buyNFT(string memory uri) external returns (uint256 tokenId) {
        bool paid = paymentToken.transferFrom(msg.sender, address(this), PRICE);
        require(paid, "Payment failed");

        tokenId = nft.mint(msg.sender, uri);

        // forge-lint: disable-next-line(reentrancy-events)
        emit NFTPurchased(msg.sender, tokenId, PRICE);
        return tokenId;
    }

    /// @notice Withdraw all CLT payments collected by the marketplace. Only the owner can call this.
    function withdrawPayments() external onlyOwner {
        uint256 amount = paymentToken.balanceOf(address(this));
        require(amount > 0, "No payments");

        emit PaymentsWithdrawn(owner, amount);

        bool sent = paymentToken.transfer(owner, amount);
        require(sent, "Withdraw failed");
    }
}
