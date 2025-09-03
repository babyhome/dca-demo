import { createPublicClient, createWalletClient, custom, http } from "viem";
import { mainnet, sepolia, arbitrum, optimism } from "viem/chains";

export const publicClient = createPublicClient({
  chain: sepolia,
  transport: http('https://sepolia.infura.io/v3/YOUR_KEY')
})


