# Assignment 10 — Multisignature Wallet

**Student:** Abdullah

## Task

Ek aisa wallet banao jiske **teen (3) owners** hon aur payment bhejne ke liye
**do (2) alag owners ki approval** lazmi ho. Yeh bhi dikhao ke:

1. **Ek approval kaafi nahi hai** — sirf 1 approval par payment execute nahi hoti.
2. **Completed payment sirf ek dafa execute ho sakti hai** — wahi payment
   dobara execute karne ki koshish revert ho jati hai (replay protection).

## Concept

Multisignature (multisig) wallet mein paisa ek bande ke control mein nahi hota.
Is assignment mein setup **2-of-3** hai:

- Wallet ke 3 owners hain.
- Koi bhi owner ek payment transaction **submit** kar sakta hai.
- Payment tabhi execute hogi jab kam az kam **2 alag owners** usay **approve**
  kar dein. Ek hi owner do dafa approve karke ginti poori nahi kar sakta,
  kyunke contract har owner ki approval alag se record karta hai
  (`isApproved` mapping).
- Sirf 1 approval par `executeTransaction` revert ho jata hai — yani
  **ek approval kaafi nahi**.
- Execute hote waqt contract transaction ko external call se **pehle**
  `executed = true` mark kar deta hai. Is liye wahi payment dobara execute
  nahi ho sakti — isay **replay protection** kehte hain.
- Owner execute hone se pehle apni approval wapas bhi le sakta hai
  (`revokeApproval`).
- Jo owner nahi hai, woh na submit kar sakta hai, na approve, na execute.

## Files

- `src/MultiSigWallet.sol` — main contract:
  - `constructor(address[3] owners)` — teen owners set karta hai; zero address
    ya duplicate owner par revert.
  - `requiredApprovals = 2`, `owners` array, `isOwner` mapping.
  - `receive()` — wallet mein ETH aane par `Deposit` event.
  - `submitTransaction(to, value, data)` — sirf owner; `SubmitTransaction` event.
  - `approveTransaction(txId)` — sirf owner, har owner ek dafa;
    `ApproveTransaction` event.
  - `revokeApproval(txId)` — apni approval wapas lena; `RevokeApproval` event.
  - `executeTransaction(txId)` — 2 approvals lazmi, executed pehle mark hota
    hai, phir `call` se payment jati hai; call fail ho to revert;
    `ExecuteTransaction` event.
  - `getTransactionCount()`, `getTransaction(txId)`, `getOwners()` — view helpers.
- `test/MultiSigWallet.t.sol` — 8 tests (koi external dependency nahi, `Vm`
  interface khud define kiya gaya hai).
- `script/DeployMultiSigWallet.s.sol` — `OWNER1`, `OWNER2`, `OWNER3`
  environment se parh kar wallet deploy karta hai.
- `foundry.toml` — Foundry configuration.
- `.env.example` — `.env` ke liye template (asli `.env` kabhi commit nahi karna).
- `.gitignore` — `.env`, `out/`, `cache/`, `broadcast/` ignore karta hai.

## Local par chalao (Foundry)

Pehle is folder mein terminal kholo, phir:

```bash
forge build
forge test
```

`forge build` contract compile karega aur `forge test` saaray tests chalayega.
Tests mein yeh check hota hai:

1. Owners sahi set hue hain aur `requiredApprovals` 2 hai.
2. Non-owner transaction submit nahi kar sakta.
3. Submit + sirf 1 approval par execute revert hota hai (ek approval kaafi nahi).
4. Doosri alag approval ke baad execute ho jata hai aur recipient ko ETH milta hai.
5. Wahi owner do dafa approve nahi kar sakta.
6. Executed payment dobara execute nahi ho sakti (replay protection).
7. Non-owner approve ya execute nahi kar sakta.
8. Duplicate ya zero-address owner ke saath deploy revert hota hai.

## Sepolia testnet par deploy karna

### 1. MetaMask mein 3 testnet accounts banao

MetaMask mein **teen alag accounts** banao (Account 1, Account 2, Account 3)
aur network **Sepolia** select karo. Teeno accounts ke public addresses note
kar lo. Deploy karne walay account mein thora sa Sepolia ETH hona chahiye
(faucet se mil jata hai) taake gas pay ho sakay.

> Sirf testnet accounts use karo. Mainnet wala account ya asli paisa kabhi
> is assignment mein use na karo.

### 2. `.env` file banao

`.env.example` ko copy karke `.env` banao aur values bharo:

```bash
SEPOLIA_RPC_URL=<apna Sepolia RPC URL>
PRIVATE_KEY=<deploy karne walay testnet account ki private key>
ACCOUNT_ADDRESS=<deploy karne walay account ka public address>
OWNER1=<pehlay owner ka public address>
OWNER2=<doosray owner ka public address>
OWNER3=<teesray owner ka public address>
```

Phir terminal mein `.env` load karo:

```bash
source .env
```

### 3. Deploy karo

```bash
forge script script/DeployMultiSigWallet.s.sol:DeployMultiSigWallet \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast
```

Output mein deployed wallet ka address milega. Usay note kar lo, masalan
`WALLET=0x...` (apna asal deployed address yahan rakho).

### 4. Wallet ko thora Sepolia ETH bhejo

MetaMask se ya Cast se wallet address par thora sa Sepolia ETH bhejo, masalan
0.01 ETH, taake payment execute ho sakay:

```bash
cast send $WALLET --value 0.01ether \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

Balance check karo:

```bash
cast balance $WALLET --rpc-url $SEPOLIA_RPC_URL
```

### 5. Submit, approve aur execute (Cast ki misaal)

Neeche wali commands misaal hain. `RECIPIENT` ki jagah jisay payment bhejni
hai uska address rakho, aur value wei mein likho (0.001 ETH = `1000000000000000` wei).

**Step A — Owner 1 payment submit kare:**

```bash
cast send $WALLET "submitTransaction(address,uint256,bytes)" \
  $RECIPIENT 1000000000000000 0x \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key <owner1 ki private key>
```

Yeh pehli transaction hai, is liye iska `txId` **0** hoga. Confirm karne ke liye:

```bash
cast call $WALLET "getTransactionCount()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast call $WALLET "getTransaction(uint256)(address,uint256,bytes,bool,uint256)" 0 \
  --rpc-url $SEPOLIA_RPC_URL
```

**Step B — Owner 1 approve kare (sirf 1 approval):**

```bash
cast send $WALLET "approveTransaction(uint256)" 0 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key <owner1 ki private key>
```

Abhi execute karne ki koshish karo ge to transaction **revert** ho jayegi,
kyunke ek approval kaafi nahi hai:

```bash
cast send $WALLET "executeTransaction(uint256)" 0 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key <owner1 ki private key>
# Expected: revert — "MultiSigWallet: insufficient approvals"
```

**Step C — Owner 2 bhi approve kare (ab 2 approvals ho gayin):**

```bash
cast send $WALLET "approveTransaction(uint256)" 0 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key <owner2 ki private key>
```

**Step D — Koi bhi owner execute kare, payment chali jayegi:**

```bash
cast send $WALLET "executeTransaction(uint256)" 0 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key <owner3 ki private key>
```

**Step E — Replay protection check karo:** wahi transaction dobara execute
karne ki koshish revert hogi, kyunke payment pehle hi execute ho chuki hai:

```bash
cast send $WALLET "executeTransaction(uint256)" 0 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key <owner1 ki private key>
# Expected: revert — "MultiSigWallet: tx already executed"
```

## Private key safety

- **Har owner apni private key khud rakhe.** Multisig ka faida hi tab hai jab
  har owner ki key alag bande ke paas ho. Kisi owner ki key doosray ko mat do.
- Private key ya seed phrase **kabhi kisi ke saath share nahi** karna — na
  chat mein, na screenshot mein, na GitHub par.
- `.env` file sirf apni machine par rakho. Yeh `.gitignore` mein hai taake
  galti se commit na ho jaye; phir bhi upload karne se pehle check kar lo ke
  `.env` shaamil nahi hai.
- Sirf **testnet-only** accounts ki keys use karo, jin mein asli paisa na ho.
