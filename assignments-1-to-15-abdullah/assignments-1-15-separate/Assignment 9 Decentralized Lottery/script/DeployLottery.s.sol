// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Lottery} from "../src/Lottery.sol";

/// @notice Foundry cheatcodes ki minimal interface (koi external dependency nahi).
interface Vm {
    function envUint(string calldata name) external view returns (uint256);
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @title DeployLottery
/// @notice Lottery ko Sepolia testnet par deploy karta hai.
/// @dev Chalane se pehle .env mein SEPOLIA_RPC_URL, PRIVATE_KEY aur
///      VRF_SUBSCRIPTION_ID set karo (kabhi .env GitHub par upload na karo).
///      Deploy ke baad Lottery ka address Chainlink VRF subscription mein
///      consumer add karna aur Automation upkeep register karna zaroori hai,
///      warna draw nahi hoga. Details README mein hain.
contract DeployLottery {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // Sepolia test USDC (Circle ka official testnet USDC).
    address public constant SEPOLIA_USDC = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;
    // Chainlink VRF v2.5 coordinator, Sepolia.
    address public constant SEPOLIA_VRF_COORDINATOR = 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B;
    // Sepolia VRF keyHash (500 gwei lane). Deploy se pehle Chainlink docs
    // (VRF supported networks page) par dobara verify kar lo ke yahi current
    // keyHash hai, kyunke lanes waqt ke saath change ho sakti hain.
    bytes32 public constant SEPOLIA_KEY_HASH =
        0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae;

    uint256 public constant ENTRY_FEE = 1e6; // 1 test USDC (USDC ke 6 decimals)
    uint256 public constant INTERVAL = 300; // har round 5 minute

    function run() external returns (Lottery lottery) {
        uint256 subscriptionId = vm.envUint("VRF_SUBSCRIPTION_ID");

        vm.startBroadcast();
        lottery = new Lottery(
            SEPOLIA_USDC,
            SEPOLIA_VRF_COORDINATOR,
            subscriptionId,
            SEPOLIA_KEY_HASH,
            ENTRY_FEE,
            INTERVAL
        );
        vm.stopBroadcast();
    }
}
