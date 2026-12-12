// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {FundMe} from "../src/FundMe.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment. Deploy karne wala account hi owner banega.
contract DeployFundMe {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (FundMe fundMe) {
        vm.startBroadcast();
        fundMe = new FundMe();
        vm.stopBroadcast();
    }
}
