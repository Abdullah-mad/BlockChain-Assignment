// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassToken} from "../src/ClassToken.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment. 1000 CLT deploy karne walay account ko milenge.
contract DeployClassToken {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (ClassToken token) {
        vm.startBroadcast();
        token = new ClassToken();
        vm.stopBroadcast();
    }
}
