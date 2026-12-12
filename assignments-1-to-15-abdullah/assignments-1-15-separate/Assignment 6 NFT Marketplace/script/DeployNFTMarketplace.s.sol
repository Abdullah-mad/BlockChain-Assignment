// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassToken} from "../src/ClassToken.sol";
import {ClassNFT} from "../src/ClassNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployNFTMarketplace {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (ClassToken token, ClassNFT nft, NFTMarketplace marketplace) {
        vm.startBroadcast();

        token = new ClassToken();
        nft = new ClassNFT();
        marketplace = new NFTMarketplace(address(token), address(nft));

        vm.stopBroadcast();

        return (token, nft, marketplace);
    }
}
