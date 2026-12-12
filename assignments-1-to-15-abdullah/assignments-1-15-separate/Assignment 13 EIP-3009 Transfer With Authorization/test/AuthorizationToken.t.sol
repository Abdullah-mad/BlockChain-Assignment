// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AuthorizationToken} from "../src/AuthorizationToken.sol";

interface Vm {
    function addr(uint256 privateKey) external pure returns (address);
    function sign(uint256 privateKey, bytes32 digest)
        external
        pure
        returns (uint8 v, bytes32 r, bytes32 s);
    function prank(address msgSender) external;
    function warp(uint256 newTimestamp) external;
    function expectRevert() external;
}

contract AuthorizationTokenTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    AuthorizationToken internal token;
    uint256 internal holderKey = 0xA11CE;
    address internal holder;
    address internal recipient = address(0xBEEF);
    address internal submitter = address(0xCAFE); // doosra wallet jo gas dega

    uint256 internal validAfter = 900;
    uint256 internal validBefore = 2000;
    bytes32 internal nonce = keccak256("unique-nonce-1");

    function setUp() public {
        holder = vm.addr(holderKey);
        vm.warp(1000); // validity window ke andar
        vm.prank(holder); // holder deploy kare taake initial supply usay mile
        token = new AuthorizationToken();
    }

    function _sign(
        uint256 key,
        address from,
        address to,
        uint256 value,
        uint256 after_,
        uint256 before_,
        bytes32 nonce_
    ) internal view returns (uint8 v, bytes32 r, bytes32 s) {
        bytes32 digest = token.getAuthorizationDigest(from, to, value, after_, before_, nonce_);
        return vm.sign(key, digest);
    }

    function testSecondWalletSubmitsAndPaysGas() public {
        uint256 value = 25 ether;
        (uint8 v, bytes32 r, bytes32 s) =
            _sign(holderKey, holder, recipient, value, validAfter, validBefore, nonce);

        // Holder khud transaction nahi bhejta; submitter bhejta hai aur gas deta hai.
        vm.prank(submitter);
        token.transferWithAuthorization(
            holder, recipient, value, validAfter, validBefore, nonce, v, r, s
        );

        require(token.balanceOf(recipient) == value, "recipient ko tokens milne chahiyein");
        require(token.balanceOf(holder) == 1000 ether - value, "holder ka balance kam hona chahiye");
        require(token.balanceOf(submitter) == 0, "submitter ko tokens nahi milne chahiyein");
        require(token.authorizationState(holder, nonce), "nonce istemal shuda mark hona chahiye");
    }

    function testAuthorizationWorksOnlyOnce() public {
        uint256 value = 10 ether;
        (uint8 v, bytes32 r, bytes32 s) =
            _sign(holderKey, holder, recipient, value, validAfter, validBefore, nonce);

        vm.prank(submitter);
        token.transferWithAuthorization(
            holder, recipient, value, validAfter, validBefore, nonce, v, r, s
        );

        // Wahi authorization dobara submit karne par revert.
        vm.prank(submitter);
        vm.expectRevert();
        token.transferWithAuthorization(
            holder, recipient, value, validAfter, validBefore, nonce, v, r, s
        );
    }

    function testExpiredAuthorizationReverts() public {
        uint256 value = 10 ether;
        (uint8 v, bytes32 r, bytes32 s) =
            _sign(holderKey, holder, recipient, value, validAfter, validBefore, nonce);
        vm.warp(2000); // validBefore par / us ke baad
        vm.prank(submitter);
        vm.expectRevert();
        token.transferWithAuthorization(
            holder, recipient, value, validAfter, validBefore, nonce, v, r, s
        );
    }

    function testNotYetValidAuthorizationReverts() public {
        uint256 value = 10 ether;
        uint256 futureAfter = 1500;
        (uint8 v, bytes32 r, bytes32 s) =
            _sign(holderKey, holder, recipient, value, futureAfter, validBefore, nonce);
        // Abhi waqt 1000 hai, authorization 1500 ke baad valid hogi.
        vm.prank(submitter);
        vm.expectRevert();
        token.transferWithAuthorization(
            holder, recipient, value, futureAfter, validBefore, nonce, v, r, s
        );
    }

    function testWrongSignerReverts() public {
        uint256 value = 10 ether;
        // Kisi aur ki key se sign kiya gaya, lekin from holder hai.
        (uint8 v, bytes32 r, bytes32 s) =
            _sign(0xB0B, holder, recipient, value, validAfter, validBefore, nonce);
        vm.prank(submitter);
        vm.expectRevert();
        token.transferWithAuthorization(
            holder, recipient, value, validAfter, validBefore, nonce, v, r, s
        );
    }

    function testChangedAmountReverts() public {
        (uint8 v, bytes32 r, bytes32 s) =
            _sign(holderKey, holder, recipient, 10 ether, validAfter, validBefore, nonce);
        // Signature 10 ki thi, submit 999 karne ki koshish.
        vm.prank(submitter);
        vm.expectRevert();
        token.transferWithAuthorization(
            holder, recipient, 999 ether, validAfter, validBefore, nonce, v, r, s
        );
    }
}
