// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {FoundryDemo} from "../src/FoundryDemo.sol";

/// @dev forge-std use kiye baghair broadcast cheatcodes ke liye minimal Vm interface.
interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployFoundryDemo {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (FoundryDemo demo) {
        vm.startBroadcast();
        demo = new FoundryDemo();
        vm.stopBroadcast();
        return demo;
    }
}
