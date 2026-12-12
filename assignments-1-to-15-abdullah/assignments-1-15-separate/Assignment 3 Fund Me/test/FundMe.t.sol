// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {FundMe} from "../src/FundMe.sol";

interface Vm {
    function deal(address account, uint256 newBalance) external;
    function prank(address msgSender) external;
    function expectRevert() external;
}

contract FundMeTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    FundMe internal fundMe;
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);

    // Owner (ye test contract) withdraw ki raqam receive kar sakay.
    receive() external payable {}

    function setUp() public {
        fundMe = new FundMe();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function testOwnerIsDeployer() public view {
        require(fundMe.owner() == address(this), "owner deploy karne wala hona chahiye");
    }

    function testFundRecordsContribution() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        require(fundMe.contributions(alice) == 1 ether, "alice ki contribution record honi chahiye");
        require(fundMe.getBalance() == 1 ether, "contract balance 1 ETH hona chahiye");
        require(fundMe.getContributorCount() == 1, "ek contributor hona chahiye");
    }

    function testMultipleContributionsAddUp() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        vm.prank(alice);
        fundMe.fund{value: 2 ether}();
        vm.prank(bob);
        fundMe.fund{value: 0.5 ether}();
        require(fundMe.contributions(alice) == 3 ether, "alice ka total 3 ETH hona chahiye");
        require(fundMe.contributions(bob) == 0.5 ether, "bob ka total 0.5 ETH hona chahiye");
        require(fundMe.getContributorCount() == 2, "do contributors honay chahiyein");
    }

    function testZeroContributionReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        fundMe.fund{value: 0}();
    }

    function testDirectEthSendCountsAsContribution() public {
        vm.prank(alice);
        (bool success,) = address(fundMe).call{value: 1 ether}("");
        require(success, "seedha ETH bhejna kamyab hona chahiye");
        require(fundMe.contributions(alice) == 1 ether, "receive() se contribution record honi chahiye");
    }

    function testNonOwnerCannotWithdraw() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        vm.prank(alice);
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testOwnerWithdrawsEverything() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        vm.prank(bob);
        fundMe.fund{value: 2 ether}();

        uint256 ownerBalanceBefore = address(this).balance;
        fundMe.withdraw();

        require(fundMe.getBalance() == 0, "contract khaali ho jana chahiye");
        require(address(this).balance == ownerBalanceBefore + 3 ether, "owner ko 3 ETH milnay chahiyein");
        require(fundMe.contributions(alice) == 0, "withdraw ke baad record saaf ho jana chahiye");
        require(fundMe.getContributorCount() == 0, "contributors list saaf ho jani chahiye");
    }
}
