# Assignment 9: Decentralized Lottery

**Student:** Abdullah

## Task

Ek decentralized lottery banao jo entry fee **test USDC** mein le. Jab entry
period (interval) khatam ho jaye to **Chainlink Automation** khud draw start
kare, aur **Chainlink VRF** verifiable random number de kar winner select
kare. Winner ko poora USDC pot mile, phir next round khud open ho jaye.

## Concept asaan alfaaz mein

- **Lottery contract:** Players entry fee (1 test USDC) de kar enter hote
  hain. Saari fees contract mein jama ho kar pot ban jati hain.
- **Chainlink Automation = waqt par khud trigger:** Smart contract khud
  "jaag" kar kuch nahi kar sakta; kisi ko transaction bhejni parti hai.
  Automation ke nodes bar bar contract ka `checkUpkeep` function check karte
  hain. Jab woh `true` return kare (interval guzar gaya, players hain, pot
  hai, state OPEN hai) to Automation khud `performUpkeep` call kar deta hai.
  Is tarah draw kisi insaan ke button dabaye baghair waqt par start hota hai.
- **Chainlink VRF = verifiable random:** Blockchain par random number banana
  mushkil hai kyunke sab kuch public aur predictable hota hai; miner ya
  player result ko influence kar sakta hai. VRF (Verifiable Random Function)
  ek aisa random number deta hai jiske saath cryptographic proof hota hai ke
  number sahi tareeqe se bana hai aur kisi ne usay change nahi kiya.
  Coordinator pehle request leta hai, phir alag transaction mein
  `rawFulfillRandomWords` callback se random number wapas bhejta hai.
- **Winner selection:** `winner = players[randomWord % players.length]`.
  Winner ko contract ka poora USDC balance milta hai, players list clear ho
  jati hai, round number barh jata hai aur next round OPEN ho jata hai.
- **Replay protection:** `rawFulfillRandomWords` sirf VRF coordinator call
  kar sakta hai aur sirf tab jab state `CALCULATING` ho. Draw complete hote
  hi state `OPEN` ho jati hai, is liye wahi fulfill dobara chalana (replay)
  revert ho jata hai aur pot do dafa nahi nikal sakta.

## Files

| File | Kaam |
| --- | --- |
| `src/Lottery.sol` | Main lottery contract: `enterLottery`, `checkUpkeep`, `performUpkeep`, `rawFulfillRandomWords`. VRF coordinator aur USDC ki minimal interfaces bhi yahin defined hain (koi external dependency nahi). |
| `src/Mocks.sol` | Tests ke liye `MockUSDC` (6 decimals wala ERC-20, `mint` ke saath) aur `MockVRFCoordinator` (request save karta hai, test ko apni marzi ka random word fulfill karne deta hai). |
| `test/Lottery.t.sol` | Foundry tests: entry, approve/balance ke baghair entry revert, `checkUpkeep` interval se pehle/baad, `performUpkeep` ke baad CALCULATING state aur entry block, fulfill par winner ko poora pot aur next round open, replay aur non-coordinator fulfill revert. |
| `script/DeployLottery.s.sol` | Sepolia deploy script. `VRF_SUBSCRIPTION_ID` environment se parhta hai. |
| `foundry.toml` | Foundry configuration. |
| `.env.example` | `.env` ke liye template (asal values kabhi commit na karo). |
| `.gitignore` | `.env`, `out/`, `cache/`, `broadcast/` ko Git se bahar rakhta hai. |

### Ahem constants (Sepolia)

- Test USDC: `0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238`
- VRF Coordinator (v2.5): `0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B`
- Entry fee: `1e6` = 1 test USDC (USDC ke 6 decimals hote hain)
- Interval: `300` seconds (5 minute ka round)
- KeyHash (500 gwei lane):
  `0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae`
  — deploy se pehle Chainlink docs ke VRF supported networks page par verify
  kar lo, lanes change ho sakti hain.
- `extraArgs` mein `nativePayment = true` hai, matlab VRF ki fees
  subscription ke **native ETH** balance se kategi. Agar subscription ko LINK
  se fund karna hai to code mein isay `false` karna hoga.

## Local build aur test

```bash
forge build
forge test
```

Saare tests pass hone chahiye. Tests mein asal Chainlink ki jagah mocks use
hote hain aur `vm.warp` se waqt aage barha kar interval simulate kiya jata
hai, is liye local test ke liye na ETH chahiye na LINK.

## Sepolia par deploy aur run karne ke steps

### 1. Test funds lo

- Sepolia ETH faucet se apne testnet wallet mein Sepolia ETH lo (gas ke liye).
- Circle ke testnet faucet se Sepolia par test USDC lo (entry fee ke liye).
- Chainlink faucet se test LINK lo (Automation upkeep fund karne ke liye).

Sirf testnet wallet use karo. Mainnet wala wallet ya asal funds kabhi is
assignment mein use na karo.

### 2. Chainlink VRF subscription banao aur fund karo

1. Chainlink VRF ke Sepolia page par jao aur wallet connect karo.
2. Nayi subscription banao. Subscription ID note kar lo (yeh ek bara number
   hota hai, yahi `.env` mein jayega).
3. Subscription ko fund karo. Is project mein `nativePayment = true` hai,
   is liye subscription mein **Sepolia ETH** dalo. (Agar LINK se fund karna
   hai to pehle code mein `nativePayment` ko `false` karo aur dobara build
   karo.) Balance zero ho to VRF request fulfill nahi hogi.

### 3. `.env` banao

`.env.example` ko copy kar ke `.env` banao aur values bharo:

```bash
SEPOLIA_RPC_URL=<apna Sepolia RPC URL>
PRIVATE_KEY=<sirf testnet wallet ki private key>
ACCOUNT_ADDRESS=<apna testnet wallet address>
VRF_SUBSCRIPTION_ID=<step 2 wali subscription ID>
```

Phir terminal mein load karo:

```bash
source .env
```

### 4. Deploy script chalao

```bash
forge script script/DeployLottery.s.sol:DeployLottery \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast
```

Output mein deployed Lottery contract ka address milega, usay note kar lo.

### 5. Lottery ko VRF subscription mein consumer add karo

VRF subscription ke page par **Add consumer** kar ke Lottery contract ka
address dalo. Yeh step miss ho jaye to `performUpkeep` ki VRF request fail
ho jayegi, kyunke coordinator sirf registered consumers ki request qabool
karta hai.

### 6. Chainlink Automation upkeep register karo

1. Chainlink Automation ke Sepolia page par **Register new upkeep** karo.
2. Trigger type **Custom logic** select karo.
3. Target contract mein Lottery ka address dalo.
4. Upkeep ko test LINK se fund karo (Automation ki fees LINK mein kategi).
5. Gas limit munasib rakho (masalan 500000) taake `performUpkeep` ki VRF
   request wali transaction fail na ho.

### 7. Lottery mein enter karo

Pehle USDC contract par Lottery ko entry fee ki approval do, phir enter karo:

```bash
# 1) Approve: Lottery ko 1 test USDC (1000000) kharch karne ki ijazat
cast send 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238 \
  "approve(address,uint256)" <LOTTERY_ADDRESS> 1000000 \
  --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

# 2) Enter
cast send <LOTTERY_ADDRESS> "enterLottery()" \
  --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

Chaho to doosre testnet wallet se bhi enter kar ke players barha sakte ho.

### 8. Draw, payout aur next round check karo

Interval (5 minute) guzarne ke baad Automation khud `performUpkeep` call
karega, VRF random number bhejega, aur winner ko pot mil jayega. Cast se
state check karo:

```bash
# Players ki tadaad
cast call <LOTTERY_ADDRESS> "getPlayerCount()(uint256)" --rpc-url $SEPOLIA_RPC_URL

# Lottery state: 0 = OPEN, 1 = CALCULATING
cast call <LOTTERY_ADDRESS> "getLotteryState()(uint8)" --rpc-url $SEPOLIA_RPC_URL

# Recent winner
cast call <LOTTERY_ADDRESS> "getRecentWinner()(address)" --rpc-url $SEPOLIA_RPC_URL

# Current round (draw ke baad barh jana chahiye)
cast call <LOTTERY_ADDRESS> "getCurrentRound()(uint256)" --rpc-url $SEPOLIA_RPC_URL

# Contract ka USDC pot (payout ke baad 0, nayi entry ke baad phir barhega)
cast call <LOTTERY_ADDRESS> "getPot()(uint256)" --rpc-url $SEPOLIA_RPC_URL

# Winner ka USDC balance
cast call 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238 \
  "balanceOf(address)(uint256)" <WINNER_ADDRESS> --rpc-url $SEPOLIA_RPC_URL
```

Draw complete hone ki nishaniyan: state wapas `0` (OPEN), players `0`,
round number ek barh gaya, recent winner set hai, aur winner ke USDC balance
mein poora pot aa gaya hai. Phir nayi entry kar ke confirm karo ke next
round chal raha hai.

Agar draw na ho to yeh check karo: subscription funded hai ya nahi, Lottery
consumer add hai ya nahi, Automation upkeep funded aur active hai ya nahi,
aur interval waqai guzar gaya hai ya nahi.

## Private key safety

- Private key sirf **testnet-only** wallet ki use karo, jismein asal paisa
  kabhi na ho.
- `.env` file kabhi GitHub par upload/commit na karo, kisi ko bhejo mat, aur
  screenshot mein bhi na dikhao. `.gitignore` mein `.env` pehle se shamil
  hai, lekin commit se pehle khud bhi check kar lo.
- Seed phrase / recovery phrase kabhi kisi file, chat ya website mein mat
  likho. Koi bhi asal service tumse seed phrase nahi mangti.
- Agar private key galti se leak ho jaye to us wallet ko foran chor do aur
  naya testnet wallet banao.
