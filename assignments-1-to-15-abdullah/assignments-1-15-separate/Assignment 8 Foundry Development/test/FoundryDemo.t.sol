// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {FoundryDemo} from "../src/FoundryDemo.sol";

/// @dev forge-std use kiye baghair Foundry cheatcodes ke liye minimal Vm interface.
interface Vm {
    function prank(address msgSender) external;
    function expectRevert(bytes4 revertData) external;
    function expectEmit(bool checkTopic1, bool checkTopic2, bool checkTopic3, bool checkData) external;
}

contract FoundryDemoTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    FoundryDemo internal demo;
    address internal nonOwner = address(0xBEEF);

    // Test mein expected event emit karne ke liye same event dobara define kiya hai.
    event NumberUpdated(uint256 oldValue, uint256 newValue);

    function setUp() public {
        demo = new FoundryDemo();
    }

    function testDeployerIsOwnerAndInitialValueIsZero() public view {
        require(demo.owner() == address(this), "owner deployer hona chahiye");
        require(demo.getNumber() == 0, "initial number 0 hona chahiye");
        require(demo.number() == 0, "public number 0 hona chahiye");
    }

    function testOwnerCanSetNumberAndEventIsEmitted() public {
        vm.expectEmit(true, true, true, true);
        emit NumberUpdated(0, 42);

        demo.setNumber(42);

        require(demo.getNumber() == 42, "number 42 hona chahiye");
        require(demo.number() == 42, "public number 42 hona chahiye");
    }

    function testNonOwnerSetNumberReverts() public {
        vm.prank(nonOwner);
        vm.expectRevert(FoundryDemo.NotOwner.selector);
        demo.setNumber(99);

        require(demo.getNumber() == 0, "revert ke baad number change nahi hona chahiye");
    }
}
