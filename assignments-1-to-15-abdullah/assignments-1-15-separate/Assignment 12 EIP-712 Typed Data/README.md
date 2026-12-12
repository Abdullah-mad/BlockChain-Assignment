Assignment 12: EIP-712 Typed Structured Data

Is assignment mein humne PaymentVerifier naam ka smart contract banaya hai, jo EIP-712 standard ke zariye structured data ki digital signature verify karta hai. Is assignment mein humne Payment naam ka struct banaya, jis mein recipient aur amount fields hain. Is ka matlab hai ke user clearly dekh sakta hai ke payment kis address ko aur kitni amount ki sign kar raha hai. Is ke saath domain separator bhi use kiya hai, jis mein contract ka naam, version, chain ID aur verifying contract ka address hota hai.

Contract mein domainSeparator() function domain ka hash generate karta hai, jabke hashPayment() Payment data ka hash banata hai. getDigest() final digest generate karta hai jo sign kiya jata hai. recoverSigner() signature se wallet address recover karta hai aur verify() check karta hai ke signature expected signer ki hai ya nahi.

Humne Foundry ke Forge aur Cast tools ki madad se contract build aur test kiya. Local testing mein 6 tests run kiye, jin mein correct signature verify karna, amount aur recipient change karne par verification fail hona, wrong signer check karna aur different contract ke domain separator ko verify karna shamil tha.

Is ke baad contract ko Sepolia testnet par deploy kiya. Cast ke zariye domain separator aur Payment ka digest generate kiya aur apni testnet private key se digest sign kiya. Phir signature ko contract ke through verify kiya, jis ka result true aaya. Aakhir mein payment ki amount change karke wahi signature dobara check ki, to result false aaya. Is tarah humne confirm kiya ke EIP-712 mein signature specific payment details aur contract domain ke saath linked hoti hai.
