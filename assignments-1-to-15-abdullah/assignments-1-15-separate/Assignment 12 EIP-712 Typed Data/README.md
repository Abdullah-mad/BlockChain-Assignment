# Assignment 12: EIP-712 Typed Structured Data

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek **Payment** message define karo jis mein `recipient` aur `amount` ho. Usay ek **domain** ke saath sign karo jo chain aur verifying contract ko identify kare, phir signature ko **on-chain verify** karo.

## Concept aasan alfaaz mein

Assignment 11 mein hum ne saada text sign kiya tha. Masla ye hai ke saada text parhne mein mushkil aur dhokay ke liye aasan hai — user ko pata hi nahi chalta woh asal mein kya sign kar raha hai.

**EIP-712** is ka hal hai: data ek saaf suthray **struct** ki shakal mein hota hai, jaise:

```solidity
struct Payment {
    address recipient;
    uint256 amount;
}
```

Wallet user ko ye fields dikha sakta hai, taake woh jaan kar sign kare ke payment kis ko aur kitni hai.

Doosri ahem cheez **domain separator** hai. Is mein contract ka naam, version, **chainId** aur **verifying contract ka address** shamil hota hai. Is ka faida: Sepolia par di gayi signature mainnet par ya kisi doosray contract par dobara istemal (replay) nahi ho sakti.

Sign honay wala digest is tarah banta hai:

```text
digest = keccak256("\x19\x01" || domainSeparator || hashPayment(payment))
```

`\x19\x01` EIP-712 ka khaas prefix hai (EIP-191 ka `\x19` aur version `\x01`).

Contract ke functions:

- `domainSeparator()` — naam, version, chainId aur is contract se bana domain hash
- `hashPayment(payment)` — Payment struct ka hash, typehash ke saath
- `getDigest(payment)` — woh digest jo asal mein sign hota hai
- `recoverSigner(payment, signature)` — signature se signer recover karta hai
- `verify(payment, signature, expectedSigner)` — true tabhi jab sab match kare

Agar `amount` ya `recipient` mein zara si bhi tabdeeli ho jaye, digest badal jata hai aur recovered address signer se match nahi karta.

## Files

```text
Assignment 12 EIP-712 Typed Data/
├── foundry.toml
├── src/
│   └── PaymentVerifier.sol
├── test/
│   └── PaymentVerifier.t.sol
├── script/
│   └── DeployPaymentVerifier.s.sol
├── .env.example
└── README.md
```

## Local build aur tests

VS Code mein ye folder kholo, Ubuntu (WSL) terminal mein ye chalao. Agar `forge: command not found` aaye to pehle `wsl -d Ubuntu` chalao, aur Foundry ka path check karo.

```bash
forge build
forge test -vv
```

6 tests pass honay chahiyein:

1. Sahi Payment signature verify hoti hai aur signer recover hota hai
2. Amount badalne par verification fail
3. Recipient badalne par verification fail
4. Ghalat expected signer par false
5. Doosray contract ka domain separator alag hota hai
6. Ghalat lambai wali signature revert hoti hai

## Sepolia par deploy / istemal

1. MetaMask mein **Sepolia** network par apna testnet account rakho, us mein thodi si Sepolia ETH honi chahiye.
2. Is folder mein `.env.example` ki copy bana kar naam `.env` rakho aur apni values daalo.
3. Terminal mein:

```bash
sed -i 's/\r$//' .env
source .env
cast wallet address --private-key $PRIVATE_KEY
```

`cast wallet address` ka jawab tumharay MetaMask walay testnet address se match hona chahiye.

Deploy karo:

```bash
forge script script/DeployPaymentVerifier.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

Contract address note kar lo. Pehle domain separator dekho — ye chainId (Sepolia = 11155111) aur is contract ke address se bandha hai:

```bash
cast call <verifier-address> "domainSeparator()(bytes32)" --rpc-url $SEPOLIA_RPC_URL
```

Ab ek Payment ka digest lo. Yahan recipient ek misali address hai aur amount 100 ether (wei mein) hai — apna doosra testnet address bhi de sakte ho:

```bash
cast call <verifier-address> "getDigest((address,uint256))(bytes32)" "(0x000000000000000000000000000000000000bEEF,100000000000000000000)" --rpc-url $SEPOLIA_RPC_URL
```

Digest ko sign karo (`--no-hash`, kyun ke digest pehle se bana hua hai):

```bash
cast wallet sign --private-key $PRIVATE_KEY --no-hash <digest>
```

Ab on-chain verify karo — jawab `true` aana chahiye:

```bash
cast call <verifier-address> "verify((address,uint256),bytes,address)(bool)" "(0x000000000000000000000000000000000000bEEF,100000000000000000000)" <signature> $ACCOUNT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
```

Phir amount badal kar (masalan aakhir mein ek zero zyada) wahi signature check karo — jawab `false` aana chahiye. Yehi saboot hai ke signature payment ki har field se bandhi hai.

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo. Signature share karna mehfooz hai, private key nahi.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet funds istemal karo, asal paisay kabhi nahi.
