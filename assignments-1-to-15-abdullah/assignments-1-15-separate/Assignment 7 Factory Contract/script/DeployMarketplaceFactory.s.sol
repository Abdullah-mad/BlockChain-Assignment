// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MarketplaceFactory} from "../src/MarketplaceFactory.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployMarketplaceFactory {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (MarketplaceFactory factory) {
        vm.startBroadcast();
        factory = new MarketplaceFactory();
        vm.stopBroadcast();
    }
}
