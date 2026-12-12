// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title EIP-712 Typed Structured Data (Assignment 12)
/// @notice Ek Payment message (recipient + amount) ko EIP-712 domain ke saath
///         sign karo. Domain chainId aur verifying contract ko identify karta
///         hai, is liye wahi signature kisi doosri chain ya contract par
///         istemal nahi ho sakti.
contract PaymentVerifier {
    struct Payment {
        address recipient;
        uint256 amount;
    }

    error InvalidSignatureLength();
    error InvalidSignature();

    bytes32 public constant DOMAIN_TYPEHASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );
    bytes32 public constant PAYMENT_TYPEHASH =
        keccak256("Payment(address recipient,uint256 amount)");

    string public constant NAME = "PaymentVerifier";
    string public constant VERSION = "1";

    /// @notice EIP-712 domain separator: naam, version, chainId aur ye contract.
    function domainSeparator() public view returns (bytes32) {
        return keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                keccak256(bytes(NAME)),
                keccak256(bytes(VERSION)),
                block.chainid,
                address(this)
            )
        );
    }

    /// @notice Payment struct ka hash (typehash ke saath).
    function hashPayment(Payment memory payment) public pure returns (bytes32) {
        return keccak256(abi.encode(PAYMENT_TYPEHASH, payment.recipient, payment.amount));
    }

    /// @notice Woh digest jo asal mein sign hota hai: "\x19\x01" + domain + struct hash.
    function getDigest(Payment memory payment) public view returns (bytes32) {
        return keccak256(abi.encodePacked("\x19\x01", domainSeparator(), hashPayment(payment)));
    }

    /// @notice Signature se signer ka address recover karo.
    function recoverSigner(Payment memory payment, bytes memory signature)
        public
        view
        returns (address)
    {
        (bytes32 r, bytes32 s, uint8 v) = splitSignature(signature);
        // forge-lint: disable-next-line(ecrecover)
        address signer = ecrecover(getDigest(payment), v, r, s);
        if (signer == address(0)) revert InvalidSignature();
        return signer;
    }

    /// @notice True tabhi jab signature isi payment aur isi signer ki ho.
    function verify(Payment memory payment, bytes memory signature, address expectedSigner)
        external
        view
        returns (bool)
    {
        return recoverSigner(payment, signature) == expectedSigner;
    }

    function splitSignature(bytes memory signature)
        internal
        pure
        returns (bytes32 r, bytes32 s, uint8 v)
    {
        if (signature.length != 65) revert InvalidSignatureLength();
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
    }
}
