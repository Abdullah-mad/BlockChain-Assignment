// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {PaymentVerifier} from "../src/PaymentVerifier.sol";

interface Vm {
    function addr(uint256 privateKey) external pure returns (address);
    function sign(uint256 privateKey, bytes32 digest)
        external
        pure
        returns (uint8 v, bytes32 r, bytes32 s);
    function expectRevert() external;
}

contract PaymentVerifierTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    PaymentVerifier internal verifier;
    uint256 internal signerKey = 0xA11CE;
    address internal signer;
    address internal recipient = address(0xBEEF);

    function setUp() public {
        verifier = new PaymentVerifier();
        signer = vm.addr(signerKey);
    }

    function _payment() internal view returns (PaymentVerifier.Payment memory) {
        return PaymentVerifier.Payment({recipient: recipient, amount: 100 ether});
    }

    function _sign(PaymentVerifier.Payment memory payment) internal view returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, verifier.getDigest(payment));
        return abi.encodePacked(r, s, v);
    }

    function testVerifyCorrectPaymentSignature() public view {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        require(verifier.verify(payment, signature, signer), "sahi signature true hona chahiye");
        require(verifier.recoverSigner(payment, signature) == signer, "signer recover hona chahiye");
    }

    function testChangedAmountFails() public view {
        bytes memory signature = _sign(_payment());
        PaymentVerifier.Payment memory changed =
            PaymentVerifier.Payment({recipient: recipient, amount: 200 ether});
        require(!verifier.verify(changed, signature, signer), "amount badalne par false");
    }

    function testChangedRecipientFails() public view {
        bytes memory signature = _sign(_payment());
        PaymentVerifier.Payment memory changed =
            PaymentVerifier.Payment({recipient: address(0xCAFE), amount: 100 ether});
        require(!verifier.verify(changed, signature, signer), "recipient badalne par false");
    }

    function testWrongExpectedSignerFails() public view {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        require(!verifier.verify(payment, signature, vm.addr(0xB0B)), "ghalat signer par false");
    }

    function testDomainSeparatorBindsChainAndContract() public {
        PaymentVerifier other = new PaymentVerifier();
        require(
            verifier.domainSeparator() != other.domainSeparator(),
            "doosray contract ka domain alag hona chahiye"
        );
    }

    function testInvalidSignatureLengthReverts() public {
        vm.expectRevert();
        verifier.recoverSigner(_payment(), hex"1234");
    }
}
