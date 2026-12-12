// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MultiSigWallet} from "../src/MultiSigWallet.sol";

interface Vm {
    function envAddress(string calldata name) external view returns (address);
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployMultiSigWallet {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (MultiSigWallet wallet) {
        address owner1 = vm.envAddress("OWNER1");
        address owner2 = vm.envAddress("OWNER2");
        address owner3 = vm.envAddress("OWNER3");

        address[3] memory owners = [owner1, owner2, owner3];

        vm.startBroadcast();
        wallet = new MultiSigWallet(owners);
        vm.stopBroadcast();
    }
}
