# Assignment 3: Fund Me Contract

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek contract banao jo **ETH contributions** qabool karay, har address ki contribution **record** karay, aur **sirf owner** ko saari raqam withdraw karne de.

## Concept aasan alfaaz mein

`FundMe` ek digital gullak (donation box) hai:

- `fund()` — koi bhi ETH bhej sakta hai. Contract `contributions` mapping mein likh leta hai ke kis address ne total kitna diya, aur `Funded` event emit karta hai.
- `receive()` — agar koi `fund()` call kiye baghair seedha contract ke address par ETH bhej de, to ye function chal jata hai aur wo bhi contribution ban jati hai.
- `withdraw()` — sirf **owner** (deploy karne wala) saari raqam nikaal sakta hai. `onlyOwner` modifier ye check karta hai; koi aur call karay to transaction revert ho jati hai.
- Withdraw par pehle saara record saaf hota hai, phir paisa bheja jata hai. Is tartib ko **checks-effects-interactions** kehte hain aur ye reentrancy hamlay se bachati hai.

**Mapping** ek register ki tarah hai: address do, us ki contribution mil jati hai. Lekin mapping ki saari entries gini nahi ja sakti, is liye contributors ki alag **array** bhi rakhi hai taake withdraw par har ek ka record saaf kiya ja sakay.

## Files

```text
Assignment 3 Fund Me/
├── src/
│   └── FundMe.sol
├── test/
│   └── FundMe.t.sol
├── script/
│   └── DeployFundMe.s.sol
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

7 tests pass honay chahiyein:

1. Owner deploy karne wala hota hai
2. `fund()` contribution record karta hai
3. Kai contributions jama hoti hain, har address ka total alag rehta hai
4. Zero ETH ki contribution revert hoti hai
5. Seedha ETH bhejna (`receive()`) bhi contribution banta hai
6. Owner ke ilawa koi withdraw nahi kar sakta
7. Owner withdraw karay to saari raqam milti hai aur record saaf ho jata hai

## Sepolia testnet par deploy

1. MetaMask mein **Sepolia** network par apna testnet account rakho, us mein thora Sepolia ETH hona chahiye.
2. Is folder mein `.env.example` ki copy bana kar naam `.env` rakho aur apni values daalo.
3. Terminal mein deploy karo:

```bash
sed -i 's/\r$//' .env
source .env
cast wallet address --private-key $PRIVATE_KEY
forge script script/DeployFundMe.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

4. Output mein FundMe ka contract address aayega, wo note kar lo.

5. Contribution do (0.01 Sepolia ETH):

```bash
cast send <contract-address> "fund()" --value 0.01ether --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

6. Apni contribution aur contract balance check karo:

```bash
cast call <contract-address> "contributions(address)(uint256)" $ACCOUNT_ADDRESS --rpc-url $SEPOLIA_RPC_URL
cast call <contract-address> "getBalance()(uint256)" --rpc-url $SEPOLIA_RPC_URL
```

7. Owner honay ki haisiyat se withdraw karo:

```bash
cast send <contract-address> "withdraw()" --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

Balance dobara check karo, `0` aana chahiye.

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet ETH istemal karo, asal paisa kabhi nahi.
