# Assignment 7: Factory Contract

**Student:** Abdullah

## Task

Ek factory contract banana hai jo **ek hi transaction** mein teen contracts deploy kare:

1. Ek naya ERC-20 token (**Class Token**, symbol **CLT**)
2. Ek nayi NFT collection (**Class NFT**, symbol **CNFT**)
3. Ek NFT marketplace jo us token se NFT bechay

Factory in teenon ke addresses record bhi karti hai, taake har creator apne
projects baad mein asaani se dhoond sakay.

## Concept

### Factory pattern kya hai?

Factory ek aisa contract hai jis ka kaam doosre contracts deploy karna hai.
Jaise ek factory har order par nayi product banati hai, waise hi
`MarketplaceFactory.createMarketplace()` har call par ek naya token, ek nayi
NFT collection aur ek nayi marketplace bana deta hai. Har creator ko apna
alag project milta hai, aur kisi ko teen contracts alag alag deploy nahi
karne parte.

Solidity mein contract ke andar `new ClassToken(...)` likhne se naya contract
deploy ho jata hai. Factory teenon contracts ek ke baad ek deploy karti hai,
phir un ke addresses ek `Deployment` struct mein save kar leti hai:

```solidity
struct Deployment {
    address token;
    address nft;
    address marketplace;
}
mapping(address => Deployment[]) private _deployments;
```

Har creator ke liye ek list (array) hai, kyun ke ek hi banda kai projects
bana sakta hai. `getDeploymentCount(creator)` batata hai ke us creator ne
kitne projects banaye, aur `getDeployment(creator, index)` kisi ek project ke
teenon addresses wapas deta hai. Agar index ghalat ho (list se bahar), to
function revert kar deta hai.

### Ek ahem nuqta: supply aur ownership creator ko

Jab factory koi contract deploy karti hai, to us contract ke constructor mein
`msg.sender` factory khud hoti hai, creator nahi. Agar hum khayal na rakhen
to token ki poori supply factory ke paas chali jayegi aur marketplace ki
owner bhi factory ban jayegi — jo ghalat hai.

Is liye:

- `ClassToken` ka constructor ek `recipient` address leta hai. Factory wahan
  creator ka address (`msg.sender` of `createMarketplace`) pass karti hai, to
  1000 CLT ki initial supply creator ko milti hai.
- `NFTMarketplace` ka constructor token address, NFT address aur
  `marketplaceOwner` leta hai. Factory wahan bhi creator ka address pass
  karti hai, to marketplace ka owner creator hota hai aur wahi
  `withdrawPayments()` se payments nikaal sakta hai.

### Marketplace kaise kaam karti hai?

NFT ki price **5 CLT** hai. Kharidne ke liye buyer pehle token contract par
`approve(marketplace, 5 CLT)` karta hai, phir `buyNFT(tokenURI)` call karta
hai. Marketplace `transferFrom` se payment apne paas leti hai aur buyer ko
ek naya NFT mint kar deti hai. `NFTPurchased` event emit hota hai. Owner
kabhi bhi `withdrawPayments()` se jama shuda CLT apne wallet mein le sakta
hai.

### Event

Har naye project par factory ye event emit karti hai:

```solidity
event MarketplaceCreated(address indexed creator, address token, address nft, address marketplace);
```

Is event se koi bhi (masalan ek website) naye projects ko track kar sakta hai
bina contract ki storage parhe.

## Files

| File | Kaam |
| --- | --- |
| `src/ClassToken.sol` | ERC-20 token "Class Token" (CLT), 18 decimals, 1000 CLT initial supply recipient ko |
| `src/ClassNFT.sol` | ERC-721 style NFT "Class NFT" (CNFT), sequential token IDs 1 se shuru |
| `src/NFTMarketplace.sol` | 5 CLT mein NFT bechti hai, owner payments withdraw kar sakta hai |
| `src/MarketplaceFactory.sol` | Ek call mein teenon contracts deploy + record karti hai |
| `test/MarketplaceFactory.t.sol` | Factory ke tests (koi external library nahi) |
| `script/DeployMarketplaceFactory.s.sol` | Factory deploy karne ki script |

## Build aur Test

Project folder mein ye commands chalao:

```bash
forge build
forge test
```

`forge build` tamam contracts compile karta hai. `forge test` ye cheezen
check karta hai:

1. Ek `createMarketplace()` call teenon contracts deploy karti hai, creator
   ke paas 1000 CLT hote hain aur wahi marketplace ka owner hota hai.
2. Deployment creator ke naam par record hoti hai (count aur addresses sahi
   milte hain).
3. Do alag creators ke records alag alag rehte hain.
4. Factory se bani marketplace se asal kharidari hoti hai: 5 CLT approve,
   `buyNFT`, NFT ka owner buyer, aur payment marketplace ke paas.
5. `getDeployment` ghalat index par revert karta hai.

Saare tests pass honay chahiye.

## Sepolia Testnet par Deploy

1. MetaMask mein Sepolia network select karo aur faucet se test ETH lo.
   Sirf **testnet** wala account istemal karo jis mein asal paisay na hon.
2. `.env.example` ko copy karke `.env` banao aur apni values likho:

   ```bash
   SEPOLIA_RPC_URL=<apna Sepolia RPC URL>
   PRIVATE_KEY=<sirf testnet account ki private key>
   ACCOUNT_ADDRESS=<apna public wallet address>
   ```

3. `.env` load karke factory deploy karo:

   ```bash
   source .env
   forge script script/DeployMarketplaceFactory.s.sol \
     --rpc-url "$SEPOLIA_RPC_URL" \
     --private-key "$PRIVATE_KEY" \
     --broadcast
   ```

4. Output mein factory ka address milega. Phir `cast` se apna pehla project
   banao aur record check karo:

   ```bash
   cast send <FACTORY_ADDRESS> "createMarketplace()" \
     --rpc-url "$SEPOLIA_RPC_URL" --private-key "$PRIVATE_KEY"

   cast call <FACTORY_ADDRESS> "getDeploymentCount(address)(uint256)" \
     "$ACCOUNT_ADDRESS" --rpc-url "$SEPOLIA_RPC_URL"

   cast call <FACTORY_ADDRESS> \
     "getDeployment(address,uint256)(address,address,address)" \
     "$ACCOUNT_ADDRESS" 0 --rpc-url "$SEPOLIA_RPC_URL"
   ```

   Aakhri command tumhare token, NFT aur marketplace ke addresses degi.

## Private Key Safety

- Private key ya seed phrase **kabhi** kisi ko mat do, chat mein mat bhejo,
  aur screenshot mein mat dikhao. Jis ke paas private key hai, wallet usi ka
  hai.
- `.env` file kabhi GitHub par upload mat karo. Is project ki `.gitignore`
  mein `.env` pehle se shamil hai, lekin upload se pehle phir bhi check kar
  lo ke `.env` commit mein nahi gayi.
- Sirf testnet account ki key istemal karo jis mein asal (mainnet) funds na
  hon. Sepolia ETH ki koi asal qeemat nahi hoti, is liye practice ke liye ye
  mehfooz hai.
- `.env.example` mein sirf khaali placeholders hain — us mein kabhi asal key
  mat likho.
