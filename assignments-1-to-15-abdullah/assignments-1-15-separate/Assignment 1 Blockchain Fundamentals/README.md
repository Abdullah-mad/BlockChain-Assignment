# Assignment 1: Blockchain Fundamentals

**Course:** Blockchain & Smart Contract Development
**Student:** Abdullah

## Task

Ek Bitcoin payment ko wallet se confirmed block tak trace karo. Samjhao ke nodes kya check karte hain, miners kya karte hain, aur Ethereum smart contracts ke zariye is model ko kaise aagay barhata hai.

## 1. Bitcoin payment ka safar: wallet se confirmed block tak

Maan lo Ali ko Sara ko 0.01 BTC bhejna hai. Ye payment in steps se guzarti hai:

### Step 1: Wallet transaction banata hai
Ali ka wallet ek **transaction** banata hai jis mein likha hota hai: kis purani payment (input) se paisa aa raha hai, Sara ka address (output) kya hai, aur kitni amount hai. Phir wallet Ali ki **private key** se is transaction par **digital signature** lagata hai. Ye signature saboot hai ke paisa bhejna Ali ki marzi hai. Private key kabhi wallet se bahir nahi jaati.

### Step 2: Transaction network par broadcast hoti hai
Signed transaction Bitcoin network ke **nodes** ko bhej di jaati hai. Har node usay aagay doosray nodes ko bhejta hai, is tarah chand seconds mein poora network transaction dekh leta hai. Jo transactions abhi block mein nahi gayi, wo har node ki **mempool** (waiting list) mein pari rehti hain.

### Step 3: Nodes transaction check karte hain
Har node apne tor par ye checks karta hai (kisi par bharosa nahi, khud verify karo — yehi blockchain ka usool hai):

- **Signature sahi hai?** Transaction par laga signature bhejnay walay ki public key se match karta hai ya nahi.
- **Paisa asal mein hai?** Input mein jo purani payment istemal ho rahi hai, wo waqai maujood hai aur pehle kharch to nahi ho chuki. Isi check se **double-spending** rukti hai — ek hi coin do jagah kharch nahi ho sakta.
- **Amount theek hai?** Outputs ki total amount inputs se zyada nahi honi chahiye. Jo farq bachta hai, wo miner ki **fee** ban jata hai.
- **Format rules:** Transaction ka size, addresses ka format aur baqi protocol rules follow ho rahay hain ya nahi.

Jo transaction kisi check par fail ho, node usay reject kar deta hai aur aagay bhi nahi bhejta.

### Step 4: Miner block banata hai
**Miners** mempool se transactions chuntay hain (aam tor par zyada fee wali pehle) aur unhein ek naye **block** mein daaltay hain. Block mein pichlay block ka hash bhi hota hai, isi liye blocks ek chain mein juray hotay hain — purana block badlo to us ka hash badal jayega aur poori chain toot jayegi.

Phir miner **Proof of Work** karta hai: wo ek number (nonce) baar baar badal kar block ka hash nikaalta hai, jab tak hash ek mushkil target se neechay na aa jaye. Ye kaam jaan boojh kar mushkil aur mehnga rakha gaya hai taake koi jhooti history banana chahe to usay bepanah computing power kharch karni paray.

### Step 5: Block network ko milta hai, nodes verify karte hain
Jis miner ko sahi hash mil jaye, wo block poore network ko bhej deta hai. Baqi nodes block ko phir se check karte hain: saari transactions valid hain? Proof of Work ka hash waqai target se neechay hai? Pichlay block ka hash sahi laga hai? Sab theek ho to node block ko apni chain mein jor leta hai.

Is lamhay Ali ki payment **confirmed** ho gayi — wo block ke andar likhi ja chuki hai.

### Step 6: Confirmations barhti hain
Is block ke oopar jitnay naye blocks bantay hain, utni **confirmations** barhti hain. Ek confirmation ka matlab payment block mein aa gayi; 6 confirmations ke baad payment ko aam tor par bilkul final samjha jata hai, kyun ke itni gehri history dobara likhna practically namumkin ho jata hai. Miner ko is kaam ke badlay naye BTC (block reward) aur transactions ki fees milti hain.

## 2. Nodes aur miners mein farq

| | Node | Miner |
|---|---|---|
| Kaam | Har transaction aur block ko rules ke mutabiq check karna, poori chain ki copy rakhna | Transactions ko block mein jorna aur Proof of Work kar ke naya block banana |
| Taadad | Hazaaron, koi bhi chala sakta hai | Kam, kyun ke mehngi hardware aur bijli chahiye |
| Inaam | Koi inaam nahi, sirf apni verification | Block reward + transaction fees |

Har miner node bhi hota hai, lekin har node miner nahi hota.

## 3. Ethereum is model ko kaise aagay barhata hai

Bitcoin ka model sirf paisa bhejnay ke liye bana tha: "kis ke paas kitna hai" yehi record hota hai. Ethereum ne isi blockchain par ek qadam aagay barhaya:

- **Smart contracts:** Ethereum par sirf payment nahi, **code** bhi blockchain par rakha ja sakta hai. Smart contract ek program hai jo blockchain par rehta hai; jab koi usay call karta hai, to network ke nodes wo code chala kar result sab ke saamnay verify karte hain. "Agar ye shart poori ho to paisa bhej do" jaisi logic ab kisi bank ya darmiyani banday ke baghair, code se chalti hai.
- **Account model:** Bitcoin UTXO (purani payments ke tukray) istemal karta hai, jabke Ethereum har address ka **balance** rakhta hai, bilkul bank account ki tarah. Smart contracts ka bhi apna address aur balance hota hai.
- **Gas:** Code chalana muft nahi. Har operation ki ek qeemat **gas** mein hoti hai, jo ETH mein ada hoti hai. Is se network spam se bachta hai aur nodes ko un ke kaam ka muawza milta hai.
- **Consensus:** Ethereum ab Proof of Work ki bajaye **Proof of Stake** istemal karta hai — miners ki jagah validators ETH stake kar ke blocks banatay aur verify karte hain, jo bohat kam bijli kharch karta hai.

Aasan alfaaz mein: **Bitcoin ne paisay ko program kiya, Ethereum ne poori applications ko blockchain par chalanay ki sahoolat di** — tokens (ERC-20), NFTs (ERC-721), marketplaces aur wallets, sab smart contracts se bantay hain. Aagay ki assignments mein hum yehi cheezein Solidity aur Foundry se banayenge.

## Ahem nukaat (viva ke liye)

- Private key signature banati hai, public key/address se wo verify hota hai. Private key kabhi share nahi hoti.
- Double-spending nodes ke checks se rukti hai: kharch shuda input dobara istemal nahi ho sakta.
- Block mein pichlay block ka hash hota hai, is liye purani history badalna poori chain torr deta hai.
- Confirmation ka matlab hai payment block mein aa gayi; zyada confirmations matlab zyada final.
- Smart contract blockchain par rakha code hai jo shart poori honay par khud chal jata hai, baghair kisi darmiyani banday ke.
