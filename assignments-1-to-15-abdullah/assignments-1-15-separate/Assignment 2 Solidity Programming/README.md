# Assignment 2: Solidity Programming

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek contract likho jo ek value **store** karay, user usay **update** kar sakay, aur value badalnay par **event emit** ho. Isi contract se samjhao ke **state parhnay** aur **transaction bhejnay** mein kya farq hai.

## Concept aasan alfaaz mein

`SimpleStorage` contract ke paas ek number hai: `storedValue`. Do kaam hotay hain:

- `setValue(newValue)` — number badal deta hai aur `ValueUpdated` event emit karta hai.
- `getValue()` — number sirf parh kar wapas deta hai.

### State parhna vs transaction bhejna (is assignment ka asal point)

| | State parhna (`getValue`) | Transaction bhejna (`setValue`) |
|---|---|---|
| Blockchain badalti hai? | Nahi, sirf maujooda value dekhi jati hai | Haan, nayi value hamesha ke liye likhi jati hai |
| Gas lagti hai? | Nahi, bilkul muft | Haan, ETH mein gas deni parti hai |
| Wallet se sign karna parta hai? | Nahi | Haan, private key se signature lagta hai |
| Block ka intezaar? | Nahi, jawab foran | Haan, transaction block mein shamil honay par confirm hoti hai |
| Solidity mein pehchan | `view` ya `pure` function | Aam function jo state badlay |

**Event** ek tarah ki ghanti hai: jab value badlay to contract `ValueUpdated` event emit karta hai, jisay bahir ki apps (website, block explorer) sun kar foran jaan leti hain ke value badal gayi, purani kya thi, nayi kya hai, aur kis ne badli. Event block ke logs mein rehta hai, lekin contract khud puranay events parh nahi sakta.

## Files

```text
Assignment 2 Solidity Programming/
├── src/
│   └── SimpleStorage.sol
├── test/
│   └── SimpleStorage.t.sol
├── script/
│   └── DeploySimpleStorage.s.sol
├── foundry.toml
├── .env.example
├── .gitignore
└── README.md
```

## Local build aur tests

VS Code mein ye folder kholo, Ubuntu (WSL) terminal mein ye chalao. Agar `forge: command not found` aaye to pehle `wsl -d Ubuntu` chalao.

```bash
forge build
forge test -vv
```

5 tests pass honay chahiyein:

1. Shuru mein value 0 hai
2. `setValue(42)` ke baad value 42 parhi jati hai
3. Value badalnay par `ValueUpdated` event emit hota hai
4. Doosra user bhi value update kar sakta hai
5. Value baar baar update ho sakti hai, aakhri wali rehti hai

## Sepolia testnet par deploy

1. MetaMask mein **Sepolia** network par apna testnet account rakho, us mein thora Sepolia ETH hona chahiye.
2. Is folder mein `.env.example` ki copy bana kar naam `.env` rakho aur apni values daalo.
3. Terminal mein deploy karo:

```bash
sed -i 's/\r$//' .env
source .env
cast wallet address --private-key $PRIVATE_KEY
forge script script/DeploySimpleStorage.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

4. Output mein SimpleStorage ka contract address aayega, wo note kar lo.

5. State parho — ye muft hai, koi transaction nahi:

```bash
cast call <contract-address> "getValue()(uint256)" --rpc-url $SEPOLIA_RPC_URL
```

6. Value update karo — ye transaction hai, gas lagegi:

```bash
cast send <contract-address> "setValue(uint256)" 42 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

7. Dobara parho, jawab `42` aana chahiye. Transaction hash ko Sepolia Etherscan par kholo to `ValueUpdated` event bhi nazar aayega. Yehi farq hai: parhna muft aur foran, likhna transaction aur gas ke saath.

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet ETH istemal karo, asal paisa kabhi nahi.
