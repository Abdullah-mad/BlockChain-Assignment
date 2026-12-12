// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ContractA, ContractB} from "../src/LowLevelCall.sol";

contract LowLevelCallTest {
    ContractB internal b;
    ContractA internal a;

    function setUp() public {
        b = new ContractB();
        a = new ContractA(address(b));
    }

    function testSuccessfulCallUpdatesBStorage() public {
        (bool success, uint256 returned) = a.callSetValue(42);
        require(success, "call kamyab honi chahiye");
        require(returned == 84, "returned data dugna hona chahiye (42 * 2)");
        // Update B ki storage mein hua hai, A ki nahi.
        require(b.value() == 42, "B ki value 42 honi chahiye");
    }

    function testBSeesContractAAsCaller() public {
        a.callSetValue(7);
        // call() mein B ko msg.sender Contract A dikhta hai.
        require(b.lastCaller() == address(a), "B ko caller Contract A dikhna chahiye");
    }

    function testUnsuccessfulCallReturnsSuccessFalse() public {
        a.callSetValue(42);
        (bool success, bytes memory data) = a.callFailingFunction();
        require(!success, "failing call par success false hona chahiye");
        require(data.length > 0, "returned data mein revert ki wajah honi chahiye");
        // Nakam call ne B ki storage nahi badli.
        require(b.value() == 42, "B ki value wahi purani rehni chahiye");
    }

    function testGenericCallTarget() public {
        bytes memory payload = abi.encodeWithSignature("setValue(uint256)", 123);
        (bool success, bytes memory data) = a.callTarget(payload);
        require(success, "generic call kamyab honi chahiye");
        require(abi.decode(data, (uint256)) == 246, "returned data 246 hona chahiye");
        require(b.value() == 123, "B ki value 123 honi chahiye");
    }

    function testCallToWrongFunctionFails() public {
        bytes memory payload = abi.encodeWithSignature("koiFunctionNahiHai()");
        (bool success,) = a.callTarget(payload);
        require(!success, "ghalat function par success false hona chahiye");
    }
}
