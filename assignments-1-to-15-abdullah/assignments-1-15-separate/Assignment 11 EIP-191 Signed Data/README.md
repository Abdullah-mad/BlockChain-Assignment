Assignment 11: EIP-191 Signed Data

Is assignment mein humne `MessageVerifier` naam ka smart contract banaya hai, jo digital signatures ko verify karne ke liye use hota hai. Is mein humne EIP-191 standard use kiya hai. Jab koi user apni private key se ek plain-text message sign karta hai to uski ek digital signature generate hoti hai. Is signature ki madad se hum check kar sakte hain ke message kis wallet address se sign kiya gaya hai, bina private key share kiye.

Contract mein `getMessageHash()` aur `getEthSignedMessageHash()` functions message ka hash generate karte hain, jabke `recoverSigner()` signature se signer ka wallet address recover karta hai. `verify()` function check karta hai ke recovered address expected signer ke address se match karta hai ya nahi.

Humne Foundry ke Forge aur Cast tools ki madad se contract build aur test kiya. Local testing mein 5 tests run kiye, jin mein signature recover karna, correct message verify karna, message change karne par verification fail hona aur wrong signer check karna shamil tha.

Is ke baad contract ko Sepolia testnet par deploy kiya. Cast ke zariye ek message ka EIP-191 hash generate kiya aur apni testnet private key se usay sign kiya. Phir signature ko contract ke through verify kiya, jis ka result `true` aaya aur hamara wallet address successfully recover ho gaya. Aakhir mein message ka ek lafz change karke dobara verify kiya, to result `false` aaya. Is tarah humne confirm kiya ke message mein chhoti si tabdeeli bhi signature verification ko fail kar deti hai.
