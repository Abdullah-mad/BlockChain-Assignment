// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ContractA, ContractB} from "../src/LowLevelCall.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment: pehle B, phir A (B ke address ke saath).
contract DeployLowLevelCall {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (ContractB b, ContractA a) {
        vm.startBroadcast();
        b = new ContractB();
        a = new ContractA(address(b));
        vm.stopBroadcast();
    }
}
