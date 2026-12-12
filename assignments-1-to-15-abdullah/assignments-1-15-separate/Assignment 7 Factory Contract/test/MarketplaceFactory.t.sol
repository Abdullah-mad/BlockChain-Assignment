// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassToken} from "../src/ClassToken.sol";
import {ClassNFT} from "../src/ClassNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";
import {MarketplaceFactory} from "../src/MarketplaceFactory.sol";

interface Vm {
    function prank(address msgSender) external;
    function expectRevert() external;
}

contract MarketplaceFactoryTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MarketplaceFactory internal factory;

    address internal creator = address(0xC1);
    address internal otherCreator = address(0xC2);

    function setUp() public {
        factory = new MarketplaceFactory();
    }

    function testCreateMarketplaceDeploysAllThree() public {
        vm.prank(creator);
        (address tokenAddress, address nftAddress, address marketplaceAddress) =
            factory.createMarketplace();

        require(tokenAddress != address(0), "Token not deployed");
        require(nftAddress != address(0), "NFT not deployed");
        require(marketplaceAddress != address(0), "Marketplace not deployed");
        require(tokenAddress != nftAddress, "Token and NFT must differ");
        require(marketplaceAddress != tokenAddress, "Marketplace and token must differ");

        ClassToken token = ClassToken(tokenAddress);
        NFTMarketplace marketplace = NFTMarketplace(marketplaceAddress);

        // Creator (not the factory) holds the full initial supply.
        require(token.balanceOf(creator) == 1000 * 10 ** 18, "Creator should hold supply");
        require(token.balanceOf(address(factory)) == 0, "Factory should hold no tokens");
        require(token.totalSupply() == 1000 * 10 ** 18, "Wrong total supply");

        // Creator (not the factory) owns the marketplace.
        require(marketplace.owner() == creator, "Creator should own marketplace");
        require(address(marketplace.token()) == tokenAddress, "Wrong marketplace token");
        require(address(marketplace.nft()) == nftAddress, "Wrong marketplace NFT");
        require(marketplace.PRICE() == 5 * 10 ** 18, "Wrong price");
    }

    function testDeploymentRecordedForCreator() public {
        require(factory.getDeploymentCount(creator) == 0, "Count should start at 0");

        vm.prank(creator);
        (address tokenAddress, address nftAddress, address marketplaceAddress) =
            factory.createMarketplace();

        require(factory.getDeploymentCount(creator) == 1, "Count should be 1");

        (address recordedToken, address recordedNft, address recordedMarketplace) =
            factory.getDeployment(creator, 0);
        require(recordedToken == tokenAddress, "Recorded token mismatch");
        require(recordedNft == nftAddress, "Recorded NFT mismatch");
        require(recordedMarketplace == marketplaceAddress, "Recorded marketplace mismatch");

        // A second call records a second, separate deployment.
        vm.prank(creator);
        factory.createMarketplace();
        require(factory.getDeploymentCount(creator) == 2, "Count should be 2");
    }

    function testSeparateCreatorsHaveSeparateRecords() public {
        vm.prank(creator);
        (address tokenA,, address marketplaceA) = factory.createMarketplace();

        vm.prank(otherCreator);
        (address tokenB,, address marketplaceB) = factory.createMarketplace();

        require(factory.getDeploymentCount(creator) == 1, "Creator count should be 1");
        require(factory.getDeploymentCount(otherCreator) == 1, "Other count should be 1");
        require(tokenA != tokenB, "Each creator gets a new token");
        require(marketplaceA != marketplaceB, "Each creator gets a new marketplace");

        require(ClassToken(tokenA).balanceOf(creator) == 1000 * 10 ** 18, "Creator A supply");
        require(ClassToken(tokenB).balanceOf(otherCreator) == 1000 * 10 ** 18, "Creator B supply");
        require(NFTMarketplace(marketplaceA).owner() == creator, "Owner A mismatch");
        require(NFTMarketplace(marketplaceB).owner() == otherCreator, "Owner B mismatch");

        (address recordedA,,) = factory.getDeployment(creator, 0);
        (address recordedB,,) = factory.getDeployment(otherCreator, 0);
        require(recordedA == tokenA, "Creator A record mismatch");
        require(recordedB == tokenB, "Creator B record mismatch");
    }

    function testBuyThroughFactoryMarketplace() public {
        vm.prank(creator);
        (address tokenAddress, address nftAddress, address marketplaceAddress) =
            factory.createMarketplace();

        ClassToken token = ClassToken(tokenAddress);
        ClassNFT nft = ClassNFT(nftAddress);
        NFTMarketplace marketplace = NFTMarketplace(marketplaceAddress);

        vm.prank(creator);
        token.approve(marketplaceAddress, 5 * 10 ** 18);

        vm.prank(creator);
        uint256 tokenId = marketplace.buyNFT("ipfs://class-nft/1");

        require(tokenId == 1, "First token ID should be 1");
        require(nft.ownerOf(1) == creator, "Buyer should own the NFT");
        require(nft.balanceOf(creator) == 1, "Buyer NFT balance should be 1");
        require(token.balanceOf(marketplaceAddress) == 5 * 10 ** 18, "Marketplace payment");
        require(token.balanceOf(creator) == 995 * 10 ** 18, "Buyer balance after payment");
    }

    function testGetDeploymentOutOfRangeReverts() public {
        vm.prank(creator);
        factory.createMarketplace();

        // Only index 0 exists, so index 1 must revert.
        vm.expectRevert();
        factory.getDeployment(creator, 1);
    }

    function testGetDeploymentForUnknownCreatorReverts() public {
        vm.expectRevert();
        factory.getDeployment(otherCreator, 0);
    }
}
