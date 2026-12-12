# Assignment 11: EIP-191 Signed Data

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek plain-text message wallet mein sign karo, contract mein signature se **signer ka address recover** kar ke verify karo. Phir message mein **ek lafz badal** kar dikhao ke signature ab expected signer se match nahi karti.

## Concept aasan alfaaz mein

Jab tum MetaMask mein koi message sign karte ho, tumhari private key se ek **signature** banti hai. Koi bhi shakhs us signature aur message se ye maloom kar sakta hai ke sign kis address ne kiya tha — isay **recover** karna kehte hain. Private key kabhi bahir nahi aati.

**EIP-191** ek usool hai: sign karne se pehle message ke aagay ek khaas prefix `\x19Ethereum Signed Message:\n` lagaya jata hai. Is se ye pakka ho jata hai ke ye signature sirf message ke liye hai, kisi transaction ko approve karne ke liye istemal nahi ho sakti.

Sab se ahem baat: signature message ke **har lafz** se bandhi hoti hai. Ek lafz bhi badal jaye to recovered address bilkul alag aata hai, aur verification fail ho jati hai. Yehi is assignment ka saboot hai.

Contract ke functions:

- `getMessageHash(message)` — message ka simple hash
- `getEthSignedMessageHash(message)` — EIP-191 prefix ke saath hash, yehi sign hota hai
- `recoverSigner(message, signature)` — signature se signer ka address nikaalta hai
- `verify(message, signature, expectedSigner)` — true tabhi jab recovered address expected signer ke barabar ho

## Files

```text
Assignment 11 EIP-191 Signed Data/
├── foundry.toml
├── src/
│   └── MessageVerifier.sol
├── test/
│   └── MessageVerifier.t.sol
├── script/
│   └── DeployMessageVerifier.s.sol
├── .env.example
└── README.md
```

## Local build aur tests

VS Code mein ye folder kholo, Ubuntu (WSL) terminal mein ye chalao. Agar `forge: command not found` aaye to pehle `wsl -d Ubuntu` chalao, aur Foundry ka path check karo.

```bash
forge build
forge test -vv
```

5 tests pass honay chahiyein:

1. Signature se signer ka address recover hota hai
2. Sahi message par `verify` true deta hai
3. Ek lafz badalne par signature match nahi karti
4. Ghalat expected signer par `verify` false deta hai
5. Ghalat lambai wali signature revert hoti hai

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
forge script script/DeployMessageVerifier.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

Contract address note kar lo. Ab message ka EIP-191 hash lo:

```bash
cast call <verifier-address> "getEthSignedMessageHash(string)(bytes32)" "Main ne ye message sign kiya hai" --rpc-url $SEPOLIA_RPC_URL
```

Us hash ko apni testnet private key se sign karo. `--no-hash` ka matlab hai ke hash pehle se bana hua hai, Cast usay dobara hash na kare:

```bash
cast wallet sign --private-key $PRIVATE_KEY --no-hash <hash>
```

Signature mil jayegi, jo `0x` se shuru hogi aur bohat lambi hogi. Ye signature share karna mehfooz hai, private key nahi.

Contract se verify karo — jawab `true` aana chahiye, aur `recoverSigner` tumhara apna address dega:

```bash
cast call <verifier-address> "verify(string,bytes,address)(bool)" "Main ne ye message sign kiya hai" <signature> $ACCOUNT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
cast call <verifier-address> "recoverSigner(string,bytes)(address)" "Main ne ye message sign kiya hai" <signature> --rpc-url $SEPOLIA_RPC_URL
```

Ab message mein ek lafz badal kar wahi signature check karo — jawab `false` aana chahiye:

```bash
cast call <verifier-address> "verify(string,bytes,address)(bool)" "Main ne ye message sign nahi kiya hai" <signature> $ACCOUNT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
```

Yehi is assignment ka asal saboot hai: sahi message true, badla hua message false.

MetaMask se bhi message sign kiya ja sakta hai — websites `personal_sign` istemal karti hain jo EIP-191 hi hai. Yahan hum ne Cast istemal kiya hai taake har step terminal mein nazar aaye.

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo. Signature share karna mehfooz hai, private key nahi.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet funds istemal karo, asal paisay kabhi nahi.
