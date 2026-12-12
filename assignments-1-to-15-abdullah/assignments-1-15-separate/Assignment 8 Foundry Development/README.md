# Assignment 8 — Foundry Development, Testing and Deployment

**Student:** Abdullah

## Task

Use Forge to build a contract and test a successful call and a call that should revert. Deploy it locally with Anvil, read its state with Cast, then run the deployment script on a testnet.

Roman Urdu mein matlab ye hai:

1. Ek chhota sa smart contract banao.
2. Forge se usay compile (build) karo.
3. Forge tests mein ek kamyab call aur ek revert hone wali call, dono test karo.
4. Anvil par local chain chala kar contract wahan deploy karo.
5. Cast se contract ki state read karo, phir Cast se hi number change kar ke dobara read karo.
6. Aakhir mein wahi deployment script Sepolia testnet par chalao aur wahan bhi Cast se state read karo.

## Concept — Forge, Anvil aur Cast kya hain?

Foundry ek toolkit hai. Is assignment mein is ke teen tools use honge:

### 1. Forge — build aur test

- **Forge** Solidity code ko compile karta hai aur tests chalata hai.
- `forge build` = code check + compile. Agar syntax ya type ki ghalti ho to yahin pata chal jata hai.
- `forge test` = `test/` folder ke tests chalata hai. Contract ko asal chain par bhejne se pehle hum yahin confirm kar lete hain ke logic theek hai.

### 2. Anvil — local chain

- **Anvil** tumhare apne computer par ek local Ethereum jaisi chain chalata hai.
- Ye asal network nahi hai. Is par mile hue test accounts aur test ETH sirf local practice ke liye hote hain, in ka asal paisa koi nahi hota.
- Faida ye hai ke deployment aur transactions bilkul asal chain jaisi tarah try kar sakte ho, baghair testnet ETH kharch kiye aur baghair intezaar kiye.
- Anvil band karte hi local chain ki state khatam ho jati hai. Dobara chalao to chain fresh start hoti hai.

### 3. Cast — chain se baat karna

- **Cast** command line se chain se baat karne ka tool hai.
- `cast call` = sirf state **read** karna. Ye transaction nahi bhejta, gas nahi lagti, state change nahi hoti. Misal: `getNumber()` parhna.
- `cast send` = asal **transaction** bhejna. Ye state change karta hai, is ke liye private key chahiye hoti hai aur gas lagti hai. Misal: `setNumber(42)`.
- `cast wallet address` = private key se us ka public address nikal kar check karna.

Asan yaad rakhne ka tareeqa:

| Tool | Kaam |
| --- | --- |
| Forge | Build + test |
| Anvil | Local chain |
| Cast | Chain se baat karna (read / transaction bhejna) |

## Contract — `FoundryDemo` kya karta hai?

Contract boht simple rakha gaya hai taake focus Foundry ke workflow par rahe:

- `owner` — contract deploy karne wala account. Constructor mein `owner = msg.sender` set hota hai.
- `number` — ek public `uint256` value. Shuru mein `0` hoti hai.
- `setNumber(uint256 newNumber)` — number update karta hai, lekin sirf owner call kar sakta hai (`onlyOwner` modifier). Agar koi aur call kare to transaction `NotOwner()` custom error ke saath **revert** ho jati hai, matlab fail ho jati hai aur state change nahi hoti.
- `NumberUpdated(oldValue, newValue)` event — jab number change hota hai to purani aur nayi value ke saath event emit hota hai.
- `getNumber()` — stored number wapas deta hai. Ye `view` function hai, sirf read karta hai.

Ek ahem baat: kyun ke owner wahi account hai jis ne deploy kiya, is liye `setNumber` bhi usi account (usi private key) se bhejna hoga. Kisi doosre account se bhejoge to transaction revert ho jayegi — aur yehi cheez hum test mein bhi check karte hain.

## Files

| File | Kaam |
| --- | --- |
| `src/FoundryDemo.sol` | Asal contract: `owner`, `number`, `onlyOwner`, `setNumber`, `getNumber`, `NumberUpdated` event |
| `test/FoundryDemo.t.sol` | Forge tests: owner/initial value, kamyab `setNumber` + event, non-owner ka revert |
| `script/DeployFoundryDemo.s.sol` | Deployment script: broadcast kar ke `FoundryDemo` deploy karta hai |
| `foundry.toml` | Foundry project ki settings (`src`, `out`, `libs`) |
| `.env.example` | `.env` banane ke liye template — is mein sirf khaali placeholders hain |
| `.gitignore` | `.env`, `out/`, `cache/` aur `broadcast/` ko GitHub par upload hone se rokta hai |
| `README.md` | Ye file |

Is project mein koi external dependency nahi hai (forge-std bhi nahi). Tests aur script mein Foundry cheatcodes ke liye chhota sa `Vm` interface khud define kiya gaya hai.

## Step 1 — Forge se build karo

Project folder mein terminal kholo aur chalao:

```bash
forge build
```

Agar sab theek hai to compiler success ka message dega aur compiled files `out/` folder mein ban jayengi. Agar error aaye to pehle usay parho — error mein file ka naam aur line number diya hota hai.

## Step 2 — Forge se tests chalao

```bash
forge test -vv
```

`-vv` ka matlab hai zyada detail ke saath output dikhao.

Is project mein 3 tests hain:

1. **`testDeployerIsOwnerAndInitialValueIsZero`** — deploy karne wala hi owner hai aur shuru mein number `0` hai.
2. **`testOwnerCanSetNumberAndEventIsEmitted`** — ye **successful call** wala test hai. Owner `setNumber(42)` call karta hai, value `42` ho jati hai, aur `NumberUpdated(0, 42)` event emit hota hai. Event check karne ke liye `vm.expectEmit` use hua hai.
3. **`testNonOwnerSetNumberReverts`** — ye **revert** wala test hai. `vm.prank` se call kisi doosre account ki taraf se bheji jati hai aur `vm.expectRevert` se confirm kiya jata hai ke call `NotOwner()` error ke saath revert hoti hai aur number change nahi hota.

Teeno tests pass honay chahiye. Agar koi test fail ho to `-vv` output mein wajah nazar aa jayegi.

## Step 3 — Anvil par local deploy karo

Is step ke liye **do terminals** chahiye honge. Dono isi project folder mein khulay hon.

### Terminal 1 — Anvil chalao

```bash
anvil
```

Anvil local chain start kar dega aur output mein kuch test accounts aur un ki private keys dikhayega. Is terminal ko **chalta rehne do** — band kiya to local chain bhi band ho jayegi.

> **Note:** Anvil ki test private keys sirf local chain ke liye hain. In accounts mein asal paisa nahi hota aur ye keys sab ke liye ek jaisi (public) hoti hain. Phir bhi inhein kabhi asal network par use na karo, aur asal private key kabhi Anvil wali jagah par mat likho.

### Terminal 2 — Deployment script chalao

Doosra terminal kholo. Anvil ke output (Terminal 1) se **pehle test account ki private key copy karo** aur neeche `<anvil-key>` ki jagah wo paste karo:

```bash
forge script script/DeployFoundryDemo.s.sol --rpc-url http://127.0.0.1:8545 --private-key <anvil-key> --broadcast
```

- `--rpc-url http://127.0.0.1:8545` ka matlab hai: transaction local Anvil chain par bhejo (8545 Anvil ka default port hai).
- `--broadcast` ka matlab hai: sirf simulation na karo, asal mein transaction bhej kar deploy karo.

Output mein deployed contract ka **address** milega. Us address ko note kar lo — aglay steps mein `<address>` ki jagah yehi likhna hai.

## Step 4 — Cast se state read karo (local)

Ab Cast se contract ka number parho:

```bash
cast call <address> "getNumber()(uint256)" --rpc-url http://127.0.0.1:8545
```

`<address>` ki jagah Step 3 mein mila hua contract address likho.

- `"getNumber()(uint256)"` mein pehla hissa function ka naam aur inputs hain (koi input nahi), doosra hissa return type hai.
- Jawab mein `0` aana chahiye, kyun ke abhi tak number set nahi kiya.
- Ye sirf read hai — koi transaction nahi gayi, koi gas nahi lagi.

Chaho to owner bhi read kar sakte ho:

```bash
cast call <address> "owner()(address)" --rpc-url http://127.0.0.1:8545
```

Ye Anvil ke usi pehle test account ka address hona chahiye jis se deploy kiya tha.

## Step 5 — Cast se `setNumber` bhejo aur dobara read karo (local)

Ab transaction bhej kar number `42` set karo. Wahi Anvil wali key use karo jis se deploy kiya tha, kyun ke sirf owner hi `setNumber` call kar sakta hai:

```bash
cast send <address> "setNumber(uint256)" 42 --rpc-url http://127.0.0.1:8545 --private-key <anvil-key>
```

Output mein transaction ki detail aayegi. `status 1` ka matlab hai transaction kamyab hui. (`status 0` ka matlab hota hai transaction fail/revert hui.)

Phir dobara read kar ke confirm karo:

```bash
cast call <address> "getNumber()(uint256)" --rpc-url http://127.0.0.1:8545
```

Ab jawab `42` aana chahiye. Is se confirm ho gaya ke:

1. Deployment sahi hui,
2. Transaction se state change hui, aur
3. Cast se nayi state read ho rahi hai.

**Extra try (optional):** Anvil ke kisi doosre test account ki key se `setNumber` bhejne ki koshish karo. Transaction revert hogi kyun ke wo account owner nahi hai — bilkul waisay hi jaisay test mein check kiya tha.

Local kaam mukammal ho jaye to Terminal 1 mein `Ctrl + C` daba kar Anvil band kar sakte ho.

## Step 6 — Sepolia testnet par deploy karo

Ab wahi deployment script asal testnet (Sepolia) par chalani hai. Is ke liye chahiye:

- Ek **sirf testnet ke liye** banaya gaya account (misal MetaMask ka alag account), jis mein kuch Sepolia test ETH ho (faucet se milta hai).
- Ek Sepolia RPC URL.

### 6.1 — `.env` file banao

`.env.example` ko copy kar ke `.env` banao:

```bash
cp .env.example .env
```

Phir `.env` ko editor mein khol kar values bharo:

```bash
SEPOLIA_RPC_URL=<apna-sepolia-rpc-url>
PRIVATE_KEY=<apne-testnet-account-ki-private-key>
ACCOUNT_ADDRESS=<apne-testnet-account-ka-public-address>
```

`.env` file sirf tumhare computer par rehni chahiye. Ye `.gitignore` mein pehle se shamil hai taake GitHub par upload na ho.

### 6.2 — Windows line endings saaf karo

Agar `.env` Windows par bani ya edit hui ho to har line ke aakhir mein chhupa hua `\r` (carriage return) aa sakta hai. Is se private key ki length ghalat ho jati hai aur Cast/Forge error deta hai. Is liye ye command lazmi chalao:

```bash
sed -i 's/\r$//' .env
```

### 6.3 — `.env` load karo aur address check karo

```bash
source .env
```

Phir confirm karo ke private key waqai usi account ki hai jo tum samajh rahe ho:

```bash
cast wallet address --private-key $PRIVATE_KEY
```

Jo address output mein aaye, wo `.env` wale `ACCOUNT_ADDRESS` se **match** karna chahiye. Agar match na kare to aage mat barho — pehle `.env` theek karo.

### 6.4 — Sepolia par deployment script chalao

```bash
forge script script/DeployFoundryDemo.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

Output mein Sepolia par deployed contract ka address milega. Usay note kar lo. Ye address local Anvil wale address se alag hoga.

### 6.5 — Cast se Sepolia par state read karo

```bash
cast call <address> "getNumber()(uint256)" --rpc-url $SEPOLIA_RPC_URL
```

`<address>` ki jagah Sepolia wala contract address likho. Jawab `0` aana chahiye.

Chaho to Sepolia par bhi number set kar ke dobara read kar sakte ho:

```bash
cast send <address> "setNumber(uint256)" 42 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
cast call <address> "getNumber()(uint256)" --rpc-url $SEPOLIA_RPC_URL
```

Doosri command mein `42` aana chahiye. Yaad rakho, Sepolia par har transaction mein thora sa test ETH gas mein lagta hai aur confirm honay mein kuch seconds lag sakte hain.

## Private key safety — lazmi parho

- Private key jis ke paas ho, account usi ka ho jata hai. Is liye private key **kabhi kisi ke saath share na karo**.
- Private key ka **screenshot kabhi na lo** aur na hi kisi ko bhejo.
- `.env` file **kabhi GitHub par upload na karo**. Isi liye `.env` `.gitignore` mein hai — lekin upload se pehle khud bhi check kar lo ke `.env` shamil nahi hai.
- Sirf **testnet-only account** ki key `.env` mein rakho. Jis account mein asal paisa ho, us ki key kabhi `.env` mein mat rakho aur na hi command line par likho.
- Anvil ki test keys sirf local chain ke liye hain. Un par kabhi asal ETH mat bhejo — wo keys public hain, koi bhi un accounts ka paisa nikal sakta hai.
- Agar kabhi shak ho ke key leak ho gayi hai, to us account ko chor do aur naya testnet account bana lo.

## Expected result — checklist

Assignment mukammal honay par ye sab confirm hona chahiye:

- [ ] `forge build` kamyab hota hai, koi error nahi.
- [ ] `forge test -vv` mein teeno tests pass hote hain (successful call + event, aur non-owner revert).
- [ ] Anvil par contract deploy hota hai aur address milta hai.
- [ ] Cast se local `getNumber()` pehle `0` deta hai.
- [ ] Cast se `setNumber(42)` bhejne ke baad local `getNumber()` `42` deta hai.
- [ ] Sepolia par deployment script kamyab hoti hai aur contract address milta hai.
- [ ] Cast se Sepolia par `getNumber()` read hota hai.
- [ ] `.env` GitHub par upload nahi hui aur private key kahin share nahi hui.
