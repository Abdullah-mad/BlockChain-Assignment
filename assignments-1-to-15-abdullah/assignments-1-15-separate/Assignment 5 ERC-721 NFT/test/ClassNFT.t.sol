// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassNFT} from "../src/ClassNFT.sol";

interface Vm {
    function prank(address msgSender) external;
    function expectRevert() external;
}

contract ClassNFTTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    ClassNFT internal nft;
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);

    function setUp() public {
        nft = new ClassNFT();
    }

    function testMintTwoNFTsWithDistinctIds() public {
        uint256 firstId = nft.mint(alice, "ipfs://class-nft/1");
        uint256 secondId = nft.mint(alice, "ipfs://class-nft/2");
        require(firstId != secondId, "dono token IDs alag honay chahiyein");
        require(nft.ownerOf(firstId) == alice, "pehle NFT ka owner alice hona chahiye");
        require(nft.ownerOf(secondId) == alice, "doosray NFT ka owner alice hona chahiye");
        require(nft.balanceOf(alice) == 2, "alice ke paas 2 NFTs honay chahiyein");
        require(
            keccak256(bytes(nft.tokenURI(firstId))) == keccak256(bytes("ipfs://class-nft/1")),
            "tokenURI wahi hona chahiye jo mint par diya tha"
        );
    }

    function testTransferOneNFTAndCheckOwners() public {
        uint256 firstId = nft.mint(alice, "ipfs://class-nft/1");
        uint256 secondId = nft.mint(alice, "ipfs://class-nft/2");

        vm.prank(alice);
        nft.transferFrom(alice, bob, firstId);

        require(nft.ownerOf(firstId) == bob, "transfer ke baad pehle NFT ka owner bob hona chahiye");
        require(nft.ownerOf(secondId) == alice, "doosra NFT ab bhi alice ka hona chahiye");
        require(nft.balanceOf(alice) == 1, "alice ke paas 1 NFT rehna chahiye");
        require(nft.balanceOf(bob) == 1, "bob ke paas 1 NFT hona chahiye");
    }

    function testNonOwnerCannotTransfer() public {
        uint256 tokenId = nft.mint(alice, "ipfs://class-nft/1");
        vm.prank(bob);
        vm.expectRevert();
        nft.transferFrom(alice, bob, tokenId);
    }

    function testApproveThenTransferFrom() public {
        uint256 tokenId = nft.mint(alice, "ipfs://class-nft/1");

        vm.prank(alice);
        nft.approve(bob, tokenId);
        require(nft.getApproved(tokenId) == bob, "bob approved hona chahiye");

        vm.prank(bob);
        nft.transferFrom(alice, bob, tokenId);
        require(nft.ownerOf(tokenId) == bob, "approved transfer ke baad owner bob hona chahiye");
        require(nft.getApproved(tokenId) == address(0), "transfer ke baad approval saaf ho jani chahiye");
    }

    function testOwnerOfNonexistentTokenReverts() public {
        vm.expectRevert();
        nft.ownerOf(999);
    }
}
