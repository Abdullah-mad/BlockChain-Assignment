# Assignment 14: Low-Level Call — call()

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Contract A, Contract B ke function ko low-level `call()` se bulaye. **Success flag** check karo, **returned data** parho, aur B ki storage inspect kar ke dekho ke update kahan hua.

## Concept aasan alfaaz mein

Aam tareeqa ye hai ke ek contract doosray contract ka function seedha bulata hai, jaise `b.setValue(42)`. Agar woh function revert ho jaye to poori transaction bhi revert ho jati hai.

**Low-level `call()`** is se alag hai. Tum khud calldata (function ka naam aur arguments, bytes ki shakal mein) banatay ho:

```solidity
(bool success, bytes memory data) =
    target.call(abi.encodeWithSignature("setValue(uint256)", 42));
```

Is ke teen ahem nateejay:

1. **Success flag** — call nakam ho to transaction revert nahi hoti; sirf `success = false` milta hai. Isi liye `call()` ke baad success check karna **lazmi** hai, warna nakami chup chaap guzar jayegi.
2. **Returned data** — jo kuch B ne wapas bheja woh raw `bytes` mein milta hai. Usay `abi.decode(data, (uint256))` se parhna parta hai. Nakam call mein is data mein revert ki wajah hoti hai.
3. **Storage B ki badalti hai** — `call()` mein code B ka chalta hai aur B ki hi storage update hoti hai. B ko `msg.sender` Contract A dikhta hai (asal user nahi).

Is assignment mein `ContractB.setValue` value set kar ke dugni value wapas bhejta hai taake returned data check ho sake, aur `alwaysReverts` hamesha revert hota hai taake failing call ka `success = false` dikhaya ja sake.

## Files

```text
Assignment 14 Low-Level Call/
├── foundry.toml
├── src/
│   └── LowLevelCall.sol
├── test/
│   └── LowLevelCall.t.sol
├── script/
│   └── DeployLowLevelCall.s.sol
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

1. Successful call: success true, returned data dugna, B ki value update
2. B ko `msg.sender` Contract A dikhta hai
3. Failing call: success false, returned data mein revert ki wajah, B ki value nahi badli
4. Generic `callTarget` calldata ke saath bhi kaam karta hai
5. Ghalat function naam par success false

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

Deploy karo — script pehle Contract B, phir Contract A deploy karta hai. Dono addresses note kar lo:

```bash
forge script script/DeployLowLevelCall.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

A ke zariye B ki value 42 set karo:

```bash
cast send <contract-a-address> "callSetValue(uint256)" 42 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

Ab B ki storage parho — value 42 honi chahiye aur lastCaller Contract A ka address:

```bash
cast call <contract-b-address> "value()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast call <contract-b-address> "lastCaller()(address)" --rpc-url $SEPOLIA_RPC_URL
```

Failing call ka success flag dekho (`cast call` se, baghair transaction bheje) — `false` aana chahiye:

```bash
cast call <contract-a-address> "callFailingFunction()(bool,bytes)" --rpc-url $SEPOLIA_RPC_URL
```

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo. Signature share karna mehfooz hai, private key nahi.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet funds istemal karo, asal paisay kabhi nahi.
