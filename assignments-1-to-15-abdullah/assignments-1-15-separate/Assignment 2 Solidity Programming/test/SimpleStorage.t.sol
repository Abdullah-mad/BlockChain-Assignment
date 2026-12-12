// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {SimpleStorage} from "../src/SimpleStorage.sol";

interface Vm {
    function expectEmit(bool checkTopic1, bool checkTopic2, bool checkTopic3, bool checkData, address emitter)
        external;
    function prank(address msgSender) external;
}

contract SimpleStorageTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // Test mein event dobara define kiya hai taake expectEmit se match ho.
    event ValueUpdated(uint256 oldValue, uint256 newValue, address indexed updatedBy);

    SimpleStorage internal simpleStorage;

    function setUp() public {
        simpleStorage = new SimpleStorage();
    }

    function testInitialValueIsZero() public view {
        require(simpleStorage.getValue() == 0, "shuru mein value 0 honi chahiye");
        require(simpleStorage.storedValue() == 0, "public variable se bhi 0 parhna chahiye");
    }

    function testSetValueUpdatesStoredValue() public {
        simpleStorage.setValue(42);
        require(simpleStorage.getValue() == 42, "value 42 ho jani chahiye");
    }

    function testSetValueEmitsEvent() public {
        simpleStorage.setValue(7);
        vm.expectEmit(true, false, false, true, address(simpleStorage));
        emit ValueUpdated(7, 99, address(this));
        simpleStorage.setValue(99);
    }

    function testAnotherUserCanUpdateValue() public {
        address user = address(0xB0B);
        vm.prank(user);
        simpleStorage.setValue(123);
        require(simpleStorage.getValue() == 123, "doosra user bhi update kar sakta hai");
    }

    function testValueCanBeUpdatedManyTimes() public {
        simpleStorage.setValue(1);
        simpleStorage.setValue(2);
        simpleStorage.setValue(3);
        require(simpleStorage.getValue() == 3, "aakhri value hi store rehni chahiye");
    }
}
