Assignment 6: NFT Marketplace

Is assignment mein humne `NFT Marketplace` naam ka smart contract banaya hai, jahan users apne ERC-20 tokens (CLT) de kar NFT khareed sakte hain. Is project mein teen contracts use kiye gaye hain: `ClassToken (CLT)` payment ke liye, `ClassNFT (CNFT)` NFTs create karne ke liye aur `NFTMarketplace` buying aur selling ke liye. Humne ek NFT ki price 5 CLT rakhi hai.

NFT khareedne ke liye user sab se pehle `approve()` function ke zariye marketplace ko 5 CLT use karne ki permission deta hai. Is ke baad `buyNFT()` function call karta hai, jo `transferFrom()` ke zariye buyer ke wallet se 5 CLT marketplace mein transfer karta hai. Payment receive hone ke baad marketplace `ClassNFT` contract ko call karta hai aur buyer ke liye ek naya NFT mint kar deta hai. Is tarah buyer ko ek unique Token ID mil jati hai aur `NFTPurchased` event emit hota hai.

Is ke ilawa `withdrawPayments()` function bhi banaya gaya hai, jis ke zariye sirf marketplace ka owner jama hone wale CLT tokens withdraw kar sakta hai. Agar buyer ne pehle 5 CLT approve nahi kiye ya required amount se kam approve kiye hain to NFT purchase nahi hota.

Humne Foundry ke Forge aur Cast tools se teeno contracts build aur test kiye. Local testing mein 6 tests run kiye, jin mein NFT ki price, successful purchase, payment transfer, NFT ownership aur unauthorized withdrawal ko check kiya. Is ke baad teeno contracts ko Sepolia testnet par deploy kiya. Marketplace ko 5 CLT approve kiye, `buyNFT()` call karke NFT purchase kiya aur `ownerOf()` aur `balanceOf()` ke zariye verify kiya ke NFT hamare wallet mein aa gaya hai aur 5 CLT marketplace ko receive ho gaye hain
