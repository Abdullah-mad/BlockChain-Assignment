Assignment 9: Decentralized Lottery

Is assignment mein humne `Decentralized Lottery` naam ka smart contract banaya hai, jismein users test USDC ke zariye lottery mein enter kar sakte hain. Har user ko enter hone ke liye 1 test USDC pay karna hota hai aur sab users ki payment contract mein jama hoti rehti hai. Is tarah total collected amount lottery ka prize pool yani pot ban jata hai.

Is lottery mein humne Chainlink ke do important features use kiye hain: **Chainlink Automation** aur **Chainlink VRF**. Automation ka kaam hai ke lottery ka time complete hone par automatically draw start kare, bina kisi user ke manually button press kiye. Chainlink VRF random number generate karta hai aur us ke saath cryptographic proof bhi deta hai, jis se winner ka selection verify kiya ja sakta hai.

Jab draw complete hota hai to contract random number ki madad se kisi ek player ko winner select karta hai aur poora USDC pot us ke wallet mein transfer kar deta hai. Is ke baad players ki list clear ho jati hai, round number increase hota hai aur next lottery round automatically start ho jata hai. Contract mein replay protection bhi rakhi gayi hai taake ek hi draw dobara execute na ho sake.

Humne Foundry ke Forge tools se contract build aur test kiya. Local testing mein MockUSDC aur MockVRFCoordinator use kiye, taake actual Chainlink services ke baghair lottery ke tamam functions test kiye ja saken. Tests mein entry, payment approval, time interval, winner selection, prize transfer aur unauthorized calls check kiye. Is ke baad contract ko Sepolia testnet par deploy karne ke liye Chainlink VRF subscription aur Automation upkeep configure ki, taake lottery ko testnet par run karke winner selection aur next round verify kiya ja sake.
