Assignment 8 — Foundry Development, Testing and Deployment

Is assignment mein humne `FoundryDemo` naam ka ek simple smart contract banaya hai, jismein ek `number` variable store hota hai. Is contract mein `setNumber()` function ke zariye number update kar sakte hain, lekin ye permission sirf contract owner ko di gayi hai. `getNumber()` function se hum current number read kar sakte hain. Jab number update hota hai to `NumberUpdated` event emit hota hai, jo purani aur nayi value show karta hai.

Is assignment mein humne Foundry ke teen important tools use kiye: Forge, Anvil aur Cast. Forge contract ko compile aur test karne ke liye use hota hai, Anvil apne computer par local blockchain chalata hai, jabke Cast ki madad se hum blockchain se data read kar sakte hain aur transactions bhej sakte hain.

Humne `forge build` se contract compile kiya aur `forge test -vv` se 3 tests run kiye. In tests mein check kiya ke contract deploy karne wala owner hai, owner successfully number 42 set kar sakta hai aur koi doosra user number change karne ki koshish kare to transaction revert ho jati hai.

Is ke baad humne Anvil par local blockchain start ki aur deployment script ke zariye contract deploy kiya. Cast ke `cast call` function se pehle number 0 read kiya aur `cast send` ke zariye number 42 update kiya. Phir dobara value read karke confirm ki ke number successfully change ho gaya hai. Aakhir mein wahi contract Sepolia testnet par deploy kiya aur Cast se wahan bhi contract ki state read aur update karke verify ki.
