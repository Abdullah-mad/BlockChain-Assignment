Assignment 13: EIP-3009, Transfer With Authorization

Is assignment mein humne AuthorizationToken naam ka smart contract banaya hai, jo EIP-3009 standard ke zariye tokens transfer karne ki permission deta hai. Normal ERC-20 transfer mein token owner ko khud transaction bhejni aur gas fee pay karni parti hai, lekin EIP-3009 mein owner sirf ek authorization sign karta hai. Us ke baad koi doosra wallet is authorization ko submit kar sakta hai aur transaction ki gas fee pay karta hai.

Is contract mein TransferWithAuthorization ke zariye recipient, amount, validAfter, validBefore aur unique nonce specify kiya jata hai. validAfter aur validBefore define karte hain ke authorization kis time ke darmiyan valid hogi. nonce har authorization ko unique banata hai, taake ek hi authorization dobara use na ho sake. Contract signature verify karta hai ke authorization asal token holder ne sign ki hai ya nahi.

Humne Foundry ke Forge aur Cast tools ki madad se contract build aur test kiya. Local testing mein 6 tests run kiye, jin mein successful transfer, authorization ko dobara use karna, expired authorization, wrong signer aur amount change karne par transaction revert hona check kiya.

Is ke baad contract ko Sepolia testnet par deploy kiya aur deployer ke wallet mein 1000 CLT tokens receive hue. Phir token holder ki taraf se 25 CLT transfer karne ki authorization sign ki aur doosray wallet se submit ki, jis ne gas fee pay ki. Recipient ka balance check kiya aur wahi authorization dobara submit ki, to transaction revert ho gayi kyun ke nonce pehle hi use ho chuka tha.
