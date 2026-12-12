// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassToken} from "./ClassToken.sol";
import {ClassNFT} from "./ClassNFT.sol";
import {NFTMarketplace} from "./NFTMarketplace.sol";

/// @title MarketplaceFactory
/// @notice Deploys a complete project (ERC-20 token, NFT collection and
///         marketplace) in a single transaction and records the addresses
///         for each creator.
contract MarketplaceFactory {
    struct Deployment {
        address token;
        address nft;
        address marketplace;
    }

    mapping(address => Deployment[]) private _deployments;

    event MarketplaceCreated(
        address indexed creator, address token, address nft, address marketplace
    );

    /// @notice Deploy a new token, NFT collection and marketplace for the
    ///         caller. The caller receives the token supply and owns the
    ///         marketplace; the factory only deploys and records them.
    function createMarketplace()
        external
        returns (address tokenAddress, address nftAddress, address marketplaceAddress)
    {
        ClassToken token = new ClassToken(msg.sender);
        ClassNFT nft = new ClassNFT();
        NFTMarketplace marketplace =
            new NFTMarketplace(address(token), address(nft), msg.sender);

        tokenAddress = address(token);
        nftAddress = address(nft);
        marketplaceAddress = address(marketplace);

        _deployments[msg.sender].push(
            Deployment({token: tokenAddress, nft: nftAddress, marketplace: marketplaceAddress})
        );

        // forge-lint: disable-next-line(reentrancy-events)
        emit MarketplaceCreated(msg.sender, tokenAddress, nftAddress, marketplaceAddress);
    }

    function getDeploymentCount(address creator) external view returns (uint256) {
        return _deployments[creator].length;
    }

    function getDeployment(address creator, uint256 index)
        external
        view
        returns (address token, address nft, address marketplace)
    {
        require(index < _deployments[creator].length, "Deployment index out of range");
        Deployment storage deployment = _deployments[creator][index];
        return (deployment.token, deployment.nft, deployment.marketplace);
    }
}
