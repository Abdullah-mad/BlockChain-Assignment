// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {CallerContract, LogicContract} from "../src/DelegateCall.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment: pehle LogicContract (B), phir CallerContract (A).
contract DeployDelegateCall {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (LogicContract logic, CallerContract caller) {
        vm.startBroadcast();
        logic = new LogicContract();
        caller = new CallerContract(address(logic));
        vm.stopBroadcast();
    }
}
