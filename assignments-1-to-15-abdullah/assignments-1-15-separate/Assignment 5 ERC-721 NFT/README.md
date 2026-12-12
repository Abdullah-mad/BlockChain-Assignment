Assignment 5: ERC-721 NFT

Is assignment mein humne Class NFT (CNFT) naam ka ERC-721 smart contract banaya hai. ERC-721 Ethereum ka standard hai jo NFTs create karne ke liye use hota hai. ERC-20 tokens ke baraks, har NFT unique hota hai aur us ka apna Token ID aur Token URI hota hai. Humne mint() function ke zariye do NFTs create kiye, jin ke Token IDs alag alag thay. ownerOf() function se hum check kar sakte hain ke kisi NFT ka owner kaun hai, jabke balanceOf() se pata chalta hai ke ek wallet ke paas kitne NFTs hain.

Is contract mein transferFrom() function ke zariye NFT ko ek wallet se doosray wallet mein transfer kar sakte hain. approve() function se kisi doosray address ko specific NFT transfer karne ki permission di ja sakti hai. Jab bhi NFT mint ya transfer hota hai to Transfer event emit hota hai, jis se ownership ka record maintain rehta hai.

Humne Foundry ke Forge aur Cast tools ki madad se contract build aur test kiya. Local testing mein 5 tests run kiye, jin mein do NFTs mint karna, unke Token IDs check karna, ownership verify karna aur NFT transfer karna shamil tha. Is ke baad contract ko Sepolia testnet par deploy kiya, do NFTs mint kiye aur ownerOf() se unke owners check kiye. Phir pehla NFT doosray wallet ko transfer kiya aur dobara ownership verify ki ke pehle NFT ka owner doosra wallet ho gaya hai, jabke doosra NFT pehle wallet ke paas hi raha.
