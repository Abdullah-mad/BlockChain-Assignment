# Assignment 15: Delegatecall — delegatecall()

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Contract A, Contract B ka code `delegatecall()` se chalaye, dono ke **storage layouts match** karte hon. Dono contracts ki stored values **compare** karo aur record karo ke delegated code ko `msg.sender` kaun dikhta hai.

## Concept aasan alfaaz mein

Assignment 14 mein `call()` tha: code B ka chala, **storage B ki** badli, aur B ko `msg.sender` Contract A dikha.

**`delegatecall()`** is ka ulta hai. A kehta hai: "B, tumhara code udhaar do, main usay **apni storage** par chalaunga." Nateeja:

1. **Code B ka, storage A ki** — B ka `setValue` chalta hai lekin value A mein likhi jati hai. B ki apni value bilkul nahi badalti.
2. **`msg.sender` asal caller rehta hai** — delegated code ko wohi user dikhta hai jis ne A ko bulaya tha, A khud nahi. `msg.value` bhi asal wala rehta hai.
3. **Storage layout match lazmi hai** — EVM variable ke naam nahi dekhta, sirf **slot number** dekhta hai. Dono contracts mein slot 0 par `value` aur slot 1 par `lastSender` hai, is liye B ka code A ki sahi jagah likhta hai.

### call() vs delegatecall()

| Baat | `call()` | `delegatecall()` |
| --- | --- | --- |
| Code kis ka chalta hai | B ka | B ka |
| Storage kis ki badalti hai | B ki | A ki |
| `msg.sender` B ko kaun dikhta hai | Contract A | Asal user |
| Aam istemal | Doosray contract se kaam karwana | Proxy / upgradeable contracts |

### Storage layout warning

Ye is topic ki sab se khatarnak baat hai: agar dono contracts ke layouts match na karein — masalan A mein slot 0 par `owner` ho aur B ka code slot 0 par `value` likhe — to B ka code A ke **owner ko overwrite** kar dega. Isi ghalti se asal duniya mein baray hacks hue hain. Hamesha layouts ko slot by slot match rakho, aur naye variables hamesha aakhir mein add karo, darmiyan mein kabhi nahi.

Yehi delegatecall UUPS proxy (Assignment 16) ki bunyad hai: proxy user ki storage rakhta hai aur implementation ka code delegatecall se chalata hai.

## Files

```text
Assignment 15 Delegatecall/
├── foundry.toml
├── src/
│   └── DelegateCall.sol
├── test/
│   └── DelegateCall.t.sol
├── script/
│   └── DeployDelegateCall.s.sol
├── .env.example
└── README.md
```

## Local build aur tests

VS Code mein ye folder kholo, Ubuntu (WSL) terminal mein ye chalao. Agar `forge: command not found` aaye to pehle `wsl -d Ubuntu` chalao, aur Foundry ka path check karo.

```bash
forge build
forge test -vv
```

4 tests pass honay chahiyein:

1. Delegatecall se A ki value badalti hai, B ki nahi
2. Delegated code ko `msg.sender` asal user dikhta hai, Contract A nahi
3. Dono ki stored values compare: B ko seedha bulanay se B badalta hai, delegatecall se sirf A
4. Doosra delegatecall A ki value aur lastSender overwrite karta hai, B phir bhi khaali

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

Deploy karo — script pehle LogicContract (B), phir CallerContract (A) deploy karta hai. Dono addresses note kar lo:

```bash
forge script script/DeployDelegateCall.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

A ke zariye delegatecall se value 42 set karo:

```bash
cast send <caller-a-address> "setValueViaDelegatecall(uint256)" 42 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

Ab dono ki values compare karo — A ki 42, B ki 0 honi chahiye. Aur A ka `lastSender` tumhara apna wallet address hoga, A ka address nahi:

```bash
cast call <caller-a-address> "value()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast call <logic-b-address> "value()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast call <caller-a-address> "lastSender()(address)" --rpc-url $SEPOLIA_RPC_URL
```

Yehi is assignment ka saboot hai: code B ka chala, storage A ki badli, aur `msg.sender` asal user raha.

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo. Signature share karna mehfooz hai, private key nahi.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet funds istemal karo, asal paisay kabhi nahi.
