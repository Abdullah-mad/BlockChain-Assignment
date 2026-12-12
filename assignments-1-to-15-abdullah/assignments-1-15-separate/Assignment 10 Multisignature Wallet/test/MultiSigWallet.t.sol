// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MultiSigWallet} from "../src/MultiSigWallet.sol";

interface Vm {
    function prank(address msgSender) external;
    function deal(address account, uint256 newBalance) external;
    function expectRevert() external;
    function expectRevert(bytes calldata revertData) external;
}

contract MultiSigWalletTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MultiSigWallet internal wallet;

    address internal owner1 = address(0x1001);
    address internal owner2 = address(0x1002);
    address internal owner3 = address(0x1003);
    address internal recipient = address(0x2001);
    address internal outsider = address(0x3001);

    function setUp() public {
        address[3] memory owners = [owner1, owner2, owner3];
        wallet = new MultiSigWallet(owners);
        // Wallet ko test ETH do.
        vm.deal(address(wallet), 10 ether);
    }

    // 1. Owners sahi set hue hain aur requiredApprovals 2 hai.
    function testOwnersSetCorrectly() public view {
        require(wallet.isOwner(owner1), "owner1 should be owner");
        require(wallet.isOwner(owner2), "owner2 should be owner");
        require(wallet.isOwner(owner3), "owner3 should be owner");
        require(!wallet.isOwner(outsider), "outsider should not be owner");
        require(wallet.requiredApprovals() == 2, "requiredApprovals should be 2");
        address[] memory owners = wallet.getOwners();
        require(owners.length == 3, "should have 3 owners");
        require(owners[0] == owner1, "owners[0] mismatch");
        require(owners[1] == owner2, "owners[1] mismatch");
        require(owners[2] == owner3, "owners[2] mismatch");
    }

    // 2. Non-owner transaction submit nahi kar sakta.
    function testNonOwnerCannotSubmit() public {
        vm.prank(outsider);
        vm.expectRevert();
        wallet.submitTransaction(recipient, 1 ether, "");
    }

    // 3. Ek approval kaafi nahi: submit + 1 approval par execute revert hota hai.
    function testOneApprovalIsInsufficient() public {
        vm.prank(owner1);
        wallet.submitTransaction(recipient, 1 ether, "");

        vm.prank(owner1);
        wallet.approveTransaction(0);

        (,,, bool executed, uint256 numApprovals) = wallet.getTransaction(0);
        require(numApprovals == 1, "should have 1 approval");
        require(!executed, "should not be executed");

        vm.prank(owner1);
        vm.expectRevert();
        wallet.executeTransaction(0);
    }

    // 4. Doosri alag approval ke baad execute ho jata hai aur recipient ko ETH milta hai.
    function testTwoApprovalsAllowExecute() public {
        uint256 recipientBalanceBefore = recipient.balance;

        vm.prank(owner1);
        wallet.submitTransaction(recipient, 1 ether, "");

        vm.prank(owner1);
        wallet.approveTransaction(0);

        vm.prank(owner2);
        wallet.approveTransaction(0);

        vm.prank(owner3);
        wallet.executeTransaction(0);

        require(recipient.balance == recipientBalanceBefore + 1 ether, "recipient should receive 1 ether");
        (,,, bool executed, uint256 numApprovals) = wallet.getTransaction(0);
        require(executed, "should be executed");
        require(numApprovals == 2, "should have 2 approvals");
    }

    // 5. Wahi owner do dafa approve nahi kar sakta.
    function testSameOwnerCannotApproveTwice() public {
        vm.prank(owner1);
        wallet.submitTransaction(recipient, 1 ether, "");

        vm.prank(owner1);
        wallet.approveTransaction(0);

        vm.prank(owner1);
        vm.expectRevert();
        wallet.approveTransaction(0);
    }

    // 6. Executed payment dobara execute nahi ho sakti (replay protection).
    function testExecutedPaymentCannotExecuteAgain() public {
        vm.prank(owner1);
        wallet.submitTransaction(recipient, 1 ether, "");

        vm.prank(owner1);
        wallet.approveTransaction(0);

        vm.prank(owner2);
        wallet.approveTransaction(0);

        vm.prank(owner1);
        wallet.executeTransaction(0);

        uint256 recipientBalanceAfter = recipient.balance;

        vm.prank(owner2);
        vm.expectRevert();
        wallet.executeTransaction(0);

        require(recipient.balance == recipientBalanceAfter, "recipient balance must not change again");
    }

    // 7. Non-owner approve ya execute nahi kar sakta.
    function testNonOwnerCannotApproveOrExecute() public {
        vm.prank(owner1);
        wallet.submitTransaction(recipient, 1 ether, "");

        vm.prank(outsider);
        vm.expectRevert();
        wallet.approveTransaction(0);

        vm.prank(owner1);
        wallet.approveTransaction(0);

        vm.prank(owner2);
        wallet.approveTransaction(0);

        vm.prank(outsider);
        vm.expectRevert();
        wallet.executeTransaction(0);
    }

    // 8. Duplicate ya zero-address owner ke saath deploy revert hota hai.
    function testInvalidOwnersRevert() public {
        address[3] memory duplicateOwners = [owner1, owner1, owner2];
        vm.expectRevert();
        new MultiSigWallet(duplicateOwners);

        address[3] memory zeroOwners = [owner1, owner2, address(0)];
        vm.expectRevert();
        new MultiSigWallet(zeroOwners);
    }
}
