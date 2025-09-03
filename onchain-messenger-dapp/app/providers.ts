import { WagmiProvider, createConfig, http } from "wagmi";
import { sepolia } from "viem/chains";
import { injected } from "wagmi";

// config wagmi
const config = createConfig({
  chains: [sepolia],
  connectors: [
    injected(),
  ],
  transports: {
    [sepolia.id]: http(),
  },
});



