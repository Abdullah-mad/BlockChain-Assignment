// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {SimpleStorage} from "../src/SimpleStorage.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment.
contract DeploySimpleStorage {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (SimpleStorage simpleStorage) {
        vm.startBroadcast();
        simpleStorage = new SimpleStorage();
        vm.stopBroadcast();
    }
}
