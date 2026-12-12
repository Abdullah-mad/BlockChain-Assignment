// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassNFT} from "../src/ClassNFT.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment.
contract DeployClassNFT {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (ClassNFT nft) {
        vm.startBroadcast();
        nft = new ClassNFT();
        vm.stopBroadcast();
    }
}
