# Assignment 13: EIP-3009 — Transfer With Authorization

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Token holder ek transfer **sign** kare jis mein recipient, amount, **validity window** (`validAfter` / `validBefore`) aur ek **unique nonce** ho. Phir **doosra wallet** us authorization ko submit kare aur gas de. Confirm karo ke authorization **sirf ek dafa** kaam karti hai.

## Concept aasan alfaaz mein

Aam ERC-20 transfer mein token holder ko khud transaction bhejni parti hai aur gas bhi khud deni parti hai. **EIP-3009** isay badal deta hai: holder sirf ek **signed authorization** deta hai — "mere account se is recipient ko itnay tokens, is waqt se pehle nahi aur is waqt ke baad nahi, bhej do" — aur koi doosra shakhs (relayer / submitter) woh authorization chain par submit kar ke **gas khud deta hai**. Isi liye isay gasless transfer bhi kehte hain; holder ke paas ETH na bhi ho to transfer ho sakta hai.

Authorization EIP-712 typed data hai (Assignment 12 wala tareeqa), jis ke fields hain:

```text
TransferWithAuthorization(address from,address to,uint256 value,
                          uint256 validAfter,uint256 validBefore,bytes32 nonce)
```

Har field ki hifazat:

- **validAfter / validBefore** — authorization sirf is waqt ki window mein valid hai. Jaldi submit karo to revert, dair se karo to bhi revert.
- **nonce** — har authorization ka unique number. Contract `authorizationState[from][nonce]` mein yaad rakhta hai ke ye nonce istemal ho chuka hai. Wahi authorization dobara submit karne par **revert** hota hai — yehi replay protection hai.
- **signature** — contract `ecrecover` se check karta hai ke sign waqai `from` walay holder ne kiya tha. Amount ya recipient badlo to signature match nahi karegi.

Token ka naam **Class Token (CLT)** hai, deploy karne walay ko 1000 CLT miltay hain. Aam `transfer` / `approve` / `transferFrom` bhi maujood hain taake ye mukammal ERC-20 jaisa lage.

## Files

```text
Assignment 13 EIP-3009 Transfer With Authorization/
├── foundry.toml
├── src/
│   └── AuthorizationToken.sol
├── test/
│   └── AuthorizationToken.t.sol
├── script/
│   └── DeployAuthorizationToken.s.sol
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

1. Holder sign karta hai, doosra wallet submit kar ke gas deta hai, transfer ho jata hai
2. Wahi authorization dobara istemal karne par revert (sirf ek dafa kaam karti hai)
3. Expired authorization (`validBefore` guzar gaya) revert
4. Abhi valid nahi hui authorization (`validAfter` nahi aaya) revert
5. Ghalat signer ki signature revert
6. Amount badal kar submit karne par revert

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

Deploy karo — deploy karne walay account ko 1000 CLT milenge:

```bash
forge script script/DeployAuthorizationToken.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
cast call <token-address> "balanceOf(address)(uint256)" $ACCOUNT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
```

Ab authorization ka digest banao. Values misali hain: recipient apna doosra testnet address do, value 25 CLT (wei mein), `validAfter` abhi ke waqt se pehle ka timestamp, `validBefore` ek ghanta baad ka, aur nonce koi bhi unique 32-byte value (har dafa naya nonce istemal karo):

```bash
date +%s
cast call <token-address> "getAuthorizationDigest(address,address,uint256,uint256,uint256,bytes32)(bytes32)" $ACCOUNT_ADDRESS <recipient-address> 25000000000000000000 <validAfter> <validBefore> <nonce> --rpc-url $SEPOLIA_RPC_URL
```

Digest ko holder ki key se sign karo:

```bash
cast wallet sign --private-key $PRIVATE_KEY --no-hash <digest>
```

Signature ke aakhri byte `v` hai (27 ya 28) aur pehle 32 bytes `r`, aglay 32 bytes `s` hain. Phir **doosray wallet** ki key se submit karo — yehi woh step hai jahan doosra wallet gas deta hai:

```bash
cast send <token-address> "transferWithAuthorization(address,address,uint256,uint256,uint256,bytes32,uint8,bytes32,bytes32)" $ACCOUNT_ADDRESS <recipient-address> 25000000000000000000 <validAfter> <validBefore> <nonce> <v> <r> <s> --rpc-url $SEPOLIA_RPC_URL --private-key <doosray-wallet-ki-testnet-key>
```

Recipient ka balance check karo, phir **wahi command dobara** chalao — is dafa transaction revert honi chahiye, kyun ke nonce istemal ho chuka hai. Yehi is assignment ka saboot hai.

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo. Signature share karna mehfooz hai, private key nahi.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet funds istemal karo, asal paisay kabhi nahi.
