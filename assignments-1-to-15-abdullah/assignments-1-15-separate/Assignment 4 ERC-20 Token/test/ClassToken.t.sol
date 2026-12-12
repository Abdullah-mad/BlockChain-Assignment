// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ClassToken} from "../src/ClassToken.sol";

interface Vm {
    function prank(address msgSender) external;
    function expectRevert() external;
}

contract ClassTokenTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    ClassToken internal token;
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal spender = address(0x59E9D);

    function setUp() public {
        token = new ClassToken();
    }

    function testTokenDetailsAndInitialSupply() public view {
        require(keccak256(bytes(token.name())) == keccak256(bytes("Class Token")), "naam Class Token hona chahiye");
        require(keccak256(bytes(token.symbol())) == keccak256(bytes("CLT")), "symbol CLT hona chahiye");
        require(token.decimals() == 18, "decimals 18 honay chahiyein");
        require(token.totalSupply() == 1000 ether, "total supply 1000 CLT honi chahiye");
        require(token.balanceOf(address(this)) == 1000 ether, "saari supply deployer ko milni chahiye");
    }

    function testTransferBetweenTwoWallets() public {
        token.transfer(alice, 100 ether);
        require(token.balanceOf(alice) == 100 ether, "alice ko 100 CLT milnay chahiyein");
        require(token.balanceOf(address(this)) == 900 ether, "deployer ke paas 900 CLT rehnay chahiyein");

        vm.prank(alice);
        token.transfer(bob, 40 ether);
        require(token.balanceOf(alice) == 60 ether, "alice ke paas 60 CLT rehnay chahiyein");
        require(token.balanceOf(bob) == 40 ether, "bob ko 40 CLT milnay chahiyein");
    }

    function testApproveAndTransferFromLimitedSpend() public {
        token.transfer(alice, 100 ether);

        // Alice spender ko sirf 30 CLT kharch karne ki ijazat deti hai.
        vm.prank(alice);
        token.approve(spender, 30 ether);
        require(token.allowance(alice, spender) == 30 ether, "allowance 30 CLT honi chahiye");

        // Spender alice ke tokens bob ko bhejta hai, gas spender deta hai.
        vm.prank(spender);
        token.transferFrom(alice, bob, 25 ether);
        require(token.balanceOf(bob) == 25 ether, "bob ko 25 CLT milnay chahiyein");
        require(token.balanceOf(alice) == 75 ether, "alice ke paas 75 CLT rehnay chahiyein");
        require(token.allowance(alice, spender) == 5 ether, "allowance 5 CLT reh jani chahiye");
    }

    function testTransferFromBeyondAllowanceReverts() public {
        token.transfer(alice, 100 ether);
        vm.prank(alice);
        token.approve(spender, 30 ether);

        // Ijazat 30 hai, 31 kharch karne ki koshish fail honi chahiye.
        vm.prank(spender);
        vm.expectRevert();
        token.transferFrom(alice, bob, 31 ether);
    }

    function testTransferMoreThanBalanceReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transfer(bob, 1 ether);
    }
}
