# Assignment 5: ERC-721 NFT

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Do NFTs **mint** karo jin ke **token IDs alag** hon. Ek NFT doosray wallet ko **transfer** karo aur `ownerOf` se dikhao ke transfer ke baad har token ka owner kaun hai.

## Concept aasan alfaaz mein

**ERC-721** NFTs (non-fungible tokens) ka standard hai. ERC-20 ke bar-aks, yahan har token **unique** hai: har NFT ka apna **token ID** hota hai aur apna **tokenURI**, jo us ki tasveer/metadata ki taraf ishara karta hai. Is assignment ki collection hai **Class NFT (CNFT)**.

Ahem functions:

- `mint(to, uri)` — naya NFT banata hai. Har mint par naya token ID milta hai (1, 2, 3, ...), is liye do NFTs kabhi ek jaisay nahi hotay.
- `ownerOf(tokenId)` — batata hai ke is ID ka owner is waqt kaun hai. Jo token mint hi nahi hua, us par ye revert karta hai.
- `balanceOf(address)` — ek wallet ke paas kul kitnay NFTs hain.
- `approve(approved, tokenId)` — kisi address ko sirf is ek NFT ko transfer karne ki ijazat.
- `transferFrom(from, to, tokenId)` — NFT doosray wallet ko bhejta hai. Sirf owner ya approved address ye kar sakta hai; transfer ke baad purani approval khud saaf ho jati hai.

Har mint aur transfer par `Transfer` event emit hota hai, jis se marketplaces aur wallets ownership track karte hain.

## Files

```text
Assignment 5 ERC-721 NFT/
├── src/
│   └── ClassNFT.sol
├── test/
│   └── ClassNFT.t.sol
├── script/
│   └── DeployClassNFT.s.sol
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

1. Do NFTs mint hotay hain, dono ke token IDs alag hain, `ownerOf` sahi owner batata hai
2. Ek NFT transfer karne ke baad `ownerOf` naya owner batata hai, doosra NFT wahi rehta hai
3. Jo owner nahi hai wo NFT transfer nahi kar sakta
4. `approve` ke baad approved address transfer kar sakta hai, approval saaf ho jati hai
5. Jo token mint nahi hua us ka `ownerOf` revert hota hai

## Sepolia testnet par deploy

1. MetaMask mein **Sepolia** network par apna testnet account rakho, us mein thora Sepolia ETH hona chahiye.
2. Is folder mein `.env.example` ki copy bana kar naam `.env` rakho aur apni values daalo.
3. Terminal mein deploy karo:

```bash
sed -i 's/\r$//' .env
source .env
cast wallet address --private-key $PRIVATE_KEY
forge script script/DeployClassNFT.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

4. Output mein ClassNFT ka contract address aayega, wo note kar lo.

5. Do NFTs apnay account ko mint karo:

```bash
cast send <nft-address> "mint(address,string)" $ACCOUNT_ADDRESS "ipfs://class-nft/1" --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
cast send <nft-address> "mint(address,string)" $ACCOUNT_ADDRESS "ipfs://class-nft/2" --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

6. Dono ke owner check karo — dono par tumhara address aana chahiye:

```bash
cast call <nft-address> "ownerOf(uint256)(address)" 1 --rpc-url $SEPOLIA_RPC_URL
cast call <nft-address> "ownerOf(uint256)(address)" 2 --rpc-url $SEPOLIA_RPC_URL
```

7. Token 1 doosray wallet ko transfer karo, phir dobara `ownerOf` check karo — ab token 1 ka owner doosra wallet aur token 2 ka owner tum ho gay:

```bash
cast send <nft-address> "transferFrom(address,address,uint256)" $ACCOUNT_ADDRESS <doosra-wallet-address> 1 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
cast call <nft-address> "ownerOf(uint256)(address)" 1 --rpc-url $SEPOLIA_RPC_URL
cast call <nft-address> "ownerOf(uint256)(address)" 2 --rpc-url $SEPOLIA_RPC_URL
```

## Ahem baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share mat karo.
- `.env` file `.gitignore` mein hai — ye GitHub par upload nahi honi chahiye.
- Sirf testnet account aur testnet ETH istemal karo, asal paisa kabhi nahi.
