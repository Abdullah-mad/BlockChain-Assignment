# Assignment 6: NFT Marketplace

**Student:** Abdullah

## Task

Class ki minting marketplace banana hai. User pehle marketplace ko **5 ERC-20 tokens (5 CLT)** approve karta hai, phir woh 5 CLT marketplace ko pay karta hai, aur badlay mein usay **aik naya minted NFT** milta hai. Payment aur naye token ID ke owner ko check karna hai.

## Concept aasan alfaaz mein

Is assignment mein teen contracts hain, aur teeno mil kar kaam karte hain:

1. **Class Token (CLT)** — yeh payment wala token hai. Yeh ERC-20 style token hai, yani har token aik jaisa hota hai, bilkul paisay ki tarah. Deploy karne par deployer ko 1000 CLT milte hain.
2. **Class NFT (CNFT)** — yeh NFT wala contract hai. Har NFT alag hota hai aur us ka apna token ID hota hai (1, 2, 3, ...). `ownerOf(tokenId)` batata hai ke kisi NFT ka malik kaun hai.
3. **NFT Marketplace** — yeh dukaan hai. NFT ki qeemat **5 CLT** hai.

Khareedari is tarah hoti hai:

- **Step 1 — Approve:** Buyer pehle `approve` se marketplace ko ijazat deta hai ke "tum mere account se 5 CLT le sakte ho." Approve ke baghair marketplace buyer ke tokens nahi le sakta — yahi ERC-20 ki hifazat hai.
- **Step 2 — Buy:** Buyer `buyNFT(tokenURI)` call karta hai. Marketplace `transferFrom` se buyer se 5 CLT apne paas le leta hai.
- **Step 3 — Mint:** Payment milte hi marketplace Class NFT contract se kehta hai ke buyer ke liye aik naya NFT mint karo. Naye NFT ka token ID buyer ko mil jata hai aur `NFTPurchased` event emit hota hai.

Baad mein marketplace ka owner (jo deployer hai) `withdrawPayments()` se jama shuda CLT apne account mein nikaal sakta hai. Koi aur yeh function call nahi kar sakta.

Aik ahem baat: agar buyer ne approve hi nahi kiya, ya 5 se kam CLT approve kiye, to `buyNFT` fail (revert) ho jayega aur na payment kategi, na NFT milega.

## Files

- `src/ClassToken.sol` — ERC-20 token "Class Token" (CLT), 18 decimals, initial supply 1000 CLT deployer ko. `transfer`, `approve`, `transferFrom`, `balanceOf`, `allowance`, `totalSupply` aur `Transfer` / `Approval` events.
- `src/ClassNFT.sol` — ERC-721 style NFT "Class NFT" (CNFT). `mint(to, tokenURI)` sequential token IDs (1 se shuru) ke saath, `ownerOf`, `balanceOf`, `tokenURI`, `approve` / `getApproved`, `transferFrom` (owner ya approved). Jo token exist nahi karta, us ka `ownerOf` revert karta hai.
- `src/NFTMarketplace.sol` — Marketplace contract. Constructor token aur NFT ke addresses leta hai. Qeemat `PRICE = 5 CLT`. `buyNFT(tokenURI)` payment `transferFrom` se leta hai, NFT mint kar ke buyer ko deta hai aur `NFTPurchased(buyer, tokenId, price)` event emit karta hai. `withdrawPayments()` sirf owner ke liye hai.
- `test/NFTMarketplace.t.sol` — Foundry tests (neeche tafseel hai).
- `script/DeployNFTMarketplace.s.sol` — Deploy script: pehle ClassToken, phir ClassNFT, phir NFTMarketplace deploy karta hai.
- `foundry.toml` — Foundry ki settings.
- `.env.example` — Sepolia deploy ke liye zaroori values ki misaal (koi asli value nahi).
- `.gitignore` — `.env`, `out/`, `cache/` aur `broadcast/` ko Git se bahar rakhta hai.

Koi external dependency istemal nahi hui — na forge-std, na OpenZeppelin. Test aur script mein `Vm` cheatcode interface khud define kiya gaya hai.

## Tests mein kya check hota hai

1. NFT ki qeemat 5 CLT hai.
2. Buyer 5 CLT approve kar ke NFT khareedta hai — marketplace ka balance 5 CLT ho jata hai, buyer ka balance 5 CLT kam ho jata hai, aur naye token ID ka `ownerOf` buyer hi hota hai.
3. Approve ke baghair khareedne ki koshish revert hoti hai.
4. 5 se kam CLT approve kar ke khareedne ki koshish revert hoti hai.
5. Owner `withdrawPayments()` se payments nikaal sakta hai aur usay 5 CLT mil jate hain.
6. Jo owner nahi hai, woh `withdrawPayments()` call kare to revert hota hai.

## Chalane ke steps (local)

Terminal mein project folder kholo, phir:

```bash
forge build
forge test
```

- `forge build` teeno contracts ko compile karta hai.
- `forge test` saaray tests chalata hai. Saaray tests pass honay chahiyein.

## Sepolia par deploy karne ke steps

1. `.env.example` ko copy kar ke `.env` naam ki file banao aur us mein apni values likho:
   - `SEPOLIA_RPC_URL` — apna Sepolia RPC URL.
   - `PRIVATE_KEY` — sirf apne **testnet** wallet ki private key.
   - `ACCOUNT_ADDRESS` — ussi wallet ka public address.
2. Wallet mein kuch Sepolia test ETH hona chahiye (gas ke liye).
3. Terminal mein `.env` load karo aur deploy script chalao:

```bash
set -a
source .env
set +a

forge script script/DeployNFTMarketplace.s.sol:DeployNFTMarketplace \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast
```

4. Deploy honay ke baad terminal mein teeno contracts ke addresses nazar aayenge. Unhein note kar lo.
5. Khareedari check karne ke liye pehle marketplace ko 5 CLT approve karo, phir `buyNFT` call karo (addresses apne deploy walay likho):

```bash
cast send <TOKEN_ADDRESS> "approve(address,uint256)" <MARKETPLACE_ADDRESS> 5000000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

cast send <MARKETPLACE_ADDRESS> "buyNFT(string)" "ipfs://class-nft-1" \
  --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

6. Phir check karo ke NFT ka owner tumhara address hai aur marketplace ko payment mili:

```bash
cast call <NFT_ADDRESS> "ownerOf(uint256)(address)" 1 --rpc-url $SEPOLIA_RPC_URL
cast call <TOKEN_ADDRESS> "balanceOf(address)(uint256)" <MARKETPLACE_ADDRESS> --rpc-url $SEPOLIA_RPC_URL
```

## Private key ki hifazat (bohat zaroori)

- Apni **private key ya seed phrase kabhi kisi ke saath share na karo** — na chat mein, na screenshot mein, na GitHub par. Jo bhi private key jaanta hai, woh tumhare wallet ka malik ban sakta hai.
- `.env` file sirf tumhare apne computer par rehni chahiye. Yeh `.gitignore` mein hai taake galti se GitHub par upload na ho jaye — isay waisay hi rehne do.
- Sirf testnet wallet ki private key istemal karo, jis mein asli paisay na hon.
