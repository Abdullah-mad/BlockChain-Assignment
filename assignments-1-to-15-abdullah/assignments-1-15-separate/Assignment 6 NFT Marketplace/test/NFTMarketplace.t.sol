// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassToken} from "../src/ClassToken.sol";
import {ClassNFT} from "../src/ClassNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";

interface Vm {
    function prank(address msgSender) external;
    function startPrank(address msgSender) external;
    function stopPrank() external;
    function expectRevert() external;
    function addr(uint256 privateKey) external returns (address);
}

contract NFTMarketplaceTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    ClassToken internal token;
    ClassNFT internal nft;
    NFTMarketplace internal marketplace;

    address internal buyer;
    address internal stranger;

    uint256 internal constant ONE_CLT = 10 ** 18;

    function setUp() public {
        token = new ClassToken();
        nft = new ClassNFT();
        marketplace = new NFTMarketplace(address(token), address(nft));

        buyer = vm.addr(1);
        stranger = vm.addr(2);

        // The test contract deployed ClassToken, so it holds the initial supply.
        // Give the buyer 100 CLT to spend in the tests.
        bool sent = token.transfer(buyer, 100 * ONE_CLT);
        require(sent, "Setup transfer failed");
    }

    function testPriceIsFiveCLT() public view {
        require(marketplace.PRICE() == 5 * ONE_CLT, "Price should be 5 CLT");
        require(marketplace.price() == 5 * ONE_CLT, "price() should be 5 CLT");
    }

    function testApproveAndBuyNFT() public {
        uint256 buyerBalanceBefore = token.balanceOf(buyer);

        vm.startPrank(buyer);
        bool approved = token.approve(address(marketplace), 5 * ONE_CLT);
        require(approved, "Approve failed");
        uint256 tokenId = marketplace.buyNFT("ipfs://class-nft-1");
        vm.stopPrank();

        // Payment check: marketplace received 5 CLT and the buyer paid 5 CLT.
        require(token.balanceOf(address(marketplace)) == 5 * ONE_CLT, "Marketplace should hold 5 CLT");
        require(token.balanceOf(buyer) == buyerBalanceBefore - 5 * ONE_CLT, "Buyer balance should drop by 5 CLT");

        // NFT check: the first token ID is 1 and its owner is the buyer.
        require(tokenId == 1, "First token ID should be 1");
        require(nft.ownerOf(tokenId) == buyer, "Buyer should own the new NFT");
        require(nft.balanceOf(buyer) == 1, "Buyer should have 1 NFT");
    }

    function testBuyWithoutApproveReverts() public {
        vm.expectRevert();
        vm.prank(buyer);
        marketplace.buyNFT("ipfs://class-nft-1");
    }

    function testBuyWithLessThanFiveApprovedReverts() public {
        vm.startPrank(buyer);
        bool approved = token.approve(address(marketplace), 4 * ONE_CLT);
        require(approved, "Approve failed");
        vm.stopPrank();

        vm.expectRevert();
        vm.prank(buyer);
        marketplace.buyNFT("ipfs://class-nft-1");
    }

    function testOwnerCanWithdrawPayments() public {
        _buyOneNFT();

        uint256 ownerBalanceBefore = token.balanceOf(address(this));

        // The test contract deployed the marketplace, so it is the owner.
        marketplace.withdrawPayments();

        require(token.balanceOf(address(marketplace)) == 0, "Marketplace should be empty after withdraw");
        require(
            token.balanceOf(address(this)) == ownerBalanceBefore + 5 * ONE_CLT,
            "Owner should receive the 5 CLT payment"
        );
    }

    function testNonOwnerCannotWithdrawPayments() public {
        _buyOneNFT();

        vm.expectRevert();
        vm.prank(stranger);
        marketplace.withdrawPayments();
    }

    function _buyOneNFT() internal {
        vm.startPrank(buyer);
        bool approved = token.approve(address(marketplace), 5 * ONE_CLT);
        require(approved, "Approve failed");
        marketplace.buyNFT("ipfs://class-nft-1");
        vm.stopPrank();
    }
}
