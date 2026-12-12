// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AuthorizationToken} from "../src/AuthorizationToken.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment. Deploy karne walay ko 1000 CLT miltay hain.
contract DeployAuthorizationToken {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (AuthorizationToken token) {
        vm.startBroadcast();
        token = new AuthorizationToken();
        vm.stopBroadcast();
    }
}
