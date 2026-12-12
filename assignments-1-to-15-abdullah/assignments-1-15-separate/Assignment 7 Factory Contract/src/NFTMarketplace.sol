// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassToken} from "./ClassToken.sol";
import {ClassNFT} from "./ClassNFT.sol";

/// @title NFTMarketplace
/// @notice Sells newly minted Class NFTs for a fixed price in Class Token.
///         The owner is passed in the constructor so a factory can make the
///         creator (not the factory) the marketplace owner.
contract NFTMarketplace {
    ClassToken public immutable token;
    ClassNFT public immutable nft;
    address public immutable owner;

    uint256 public constant PRICE = 5 * 10 ** 18;

    event NFTPurchased(address indexed buyer, uint256 indexed tokenId, uint256 price);
    event PaymentsWithdrawn(address indexed owner, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor(address tokenAddress, address nftAddress, address marketplaceOwner) {
        require(tokenAddress != address(0), "Token is zero address");
        require(nftAddress != address(0), "NFT is zero address");
        require(marketplaceOwner != address(0), "Owner is zero address");
        token = ClassToken(tokenAddress);
        nft = ClassNFT(nftAddress);
        owner = marketplaceOwner;
    }

    function price() external pure returns (uint256) {
        return PRICE;
    }

    /// @notice Buy an NFT: first approve this marketplace to spend PRICE
    ///         tokens, then call buyNFT. Payment is pulled with
    ///         transferFrom and a new NFT is minted to the buyer.
    function buyNFT(string calldata uri) external returns (uint256 tokenId) {
        bool paid = token.transferFrom(msg.sender, address(this), PRICE);
        require(paid, "Payment failed");
        tokenId = nft.mint(msg.sender, uri);
        // forge-lint: disable-next-line(reentrancy-events)
        emit NFTPurchased(msg.sender, tokenId, PRICE);
    }

    function withdrawPayments() external onlyOwner {
        uint256 amount = token.balanceOf(address(this));
        require(amount > 0, "No payments to withdraw");
        emit PaymentsWithdrawn(owner, amount);
        bool sent = token.transfer(owner, amount);
        require(sent, "Withdraw failed");
    }
}
