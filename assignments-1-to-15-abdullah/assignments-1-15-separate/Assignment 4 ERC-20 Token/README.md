# Assignment 4: ERC-20 Token

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek **fungible token** banao. Tokens do wallets ke darmiyan **transfer** karo, phir **approve** aur **transferFrom** se kisi doosray address ko **limited amount** kharch karne do.

## Concept aasan alfaaz mein

**ERC-20** Ethereum par fungible tokens ka standard hai. Fungible ka matlab hai har token ek jaisa — jaisay 100 rupay ka note, koi sa bhi ho qeemat ek hi hai. Is assignment ka token hai **Class Token (CLT)**, 18 decimals ke saath, total supply 1000 CLT jo deploy karne walay ko milti hai.

Teen ahem functions:

- `transfer(to, amount)` — apnay tokens seedha kisi ko bhejo.
- `approve(spender, amount)` — kisi address ko ijazat do ke wo tumharay tokens mein se itni miqdaar tak kharch kar sakay. Ye ijazat `allowance` mein record hoti hai.
- `transferFrom(from, to, amount)` — ijazat wala address tumharay tokens kisi teesray ko bhejta hai. Ijazat se ek token bhi zyada kharch ho to transaction revert ho jati hai, aur har kharch ke baad allowance kam ho jati hai.

Ye approve/transferFrom wala tareeqa hi marketplaces aur DeFi apps istemal karti hain: tum app ko limited ijazat dete ho, app tumharay tokens khud nikaal leti hai, lekin ijazat se zyada kabhi nahi.

Har transfer par `Transfer` event aur har ijazat par `Approval` event emit hota hai, jin se wallets aur explorers balance dikhatay hain.

## Files

```text
Assignment 4 ERC-20 Token/
├── src/
│   └── ClassToken.sol
├── test/
│   └── ClassToken.t.sol
├── script/
│   └── DeployClassToken.s.sol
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

1. Naam, symbol, decimals aur 1000 CLT ki initial supply sahi hai
2. Do wallets ke darmiyan transfer hota hai, balances badaltay hain
3. `approve` ke baad `transferFrom` se limited amount kharch hota hai, allowance kam hoti hai
4. Allowance se zyada kharch karne par revert hota hai
5. Balance se zyada transfer karne par revert hota hai

## Sepolia testnet par deploy

1. MetaMask mein **Sepolia** network par apna testnet account rakho, us mein thora Sepolia ETH hona chahiye.
2. Is folder mein `.env.example` ki copy bana kar naam `.env` rakho aur apni values daalo.
3. Terminal mein deploy karo:

```bash
sed -i 's/\r$//' .env
source .env
cast wallet address --private-key $PRIVATE_KEY
forge script script/DeployClassToken.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

4. Output mein ClassToken ka contract address aayega, wo note kar lo.

5. Apna balance check karo (1000 CLT = `1000000000000000000000`):

```bash
cast call <token-address> "balanceOf(address)(uint256)" $ACCOUNT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
```

6. Doosray wallet ko 100 CLT transfer karo:

```bash
cast send <token-address> "transfer(address,uint256)" <doosra-wallet-address> 100000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

7. Kisi spender ko 30 CLT ki ijazat do aur allowance check karo:

```bash
cast send <token-address> "approve(address,uint256)" <spender-address> 30000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
cast call <token-address> "allowance(address,address)(uint256)" $ACCOUNT_ADDRESS <spender-address> --rpc-url $SEPOLIA_RPC_URL
```

Spender apnay account se `transferFrom` chala kar 30 CLT tak bhej sakta hai, us se zyada nahi.

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet ETH istemal karo, asal paisa kabhi nahi.
