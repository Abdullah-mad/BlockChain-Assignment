// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {CallerContract, LogicContract} from "../src/DelegateCall.sol";

interface Vm {
    function prank(address msgSender) external;
}

contract DelegateCallTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    LogicContract internal logic; // Contract B
    CallerContract internal caller; // Contract A
    address internal user = address(0xA11CE);

    function setUp() public {
        logic = new LogicContract();
        caller = new CallerContract(address(logic));
    }

    function testDelegatecallUpdatesCallerStorageNotLogic() public {
        vm.prank(user);
        bool success = caller.setValueViaDelegatecall(42);
        require(success, "delegatecall kamyab hona chahiye");
        // A (caller) ki value badli, B (logic) ki nahi.
        require(caller.value() == 42, "A ki value 42 honi chahiye");
        require(logic.value() == 0, "B ki value 0 hi rehni chahiye");
    }

    function testDelegatedCodeSeesOriginalMsgSender() public {
        vm.prank(user);
        caller.setValueViaDelegatecall(7);
        // Delegated code ko msg.sender asal user dikha, Contract A nahi.
        require(caller.lastSender() == user, "lastSender asal user hona chahiye");
        require(caller.lastSender() != address(caller), "lastSender A nahi hona chahiye");
        require(logic.lastSender() == address(0), "B ka lastSender khaali rehna chahiye");
    }

    function testCompareBothStoredValues() public {
        // Pehle B ko seedha bulana: B ki value badlegi.
        logic.setValue(100);
        require(logic.value() == 100, "B ki value 100 honi chahiye");
        require(caller.value() == 0, "A ki value abhi 0 hai");

        // Phir delegatecall: sirf A ki value badlegi, B ki wahi rahegi.
        vm.prank(user);
        caller.setValueViaDelegatecall(42);
        require(caller.value() == 42, "A ki value 42 honi chahiye");
        require(logic.value() == 100, "B ki value 100 hi rehni chahiye");
    }

    function testSecondDelegatecallOverwritesCallerValue() public {
        vm.prank(user);
        caller.setValueViaDelegatecall(1);
        address doosraUser = address(0xB0B);
        vm.prank(doosraUser);
        caller.setValueViaDelegatecall(2);
        require(caller.value() == 2, "A ki value 2 honi chahiye");
        require(caller.lastSender() == doosraUser, "lastSender doosra user hona chahiye");
        require(logic.value() == 0, "B ki value phir bhi 0");
    }
}
