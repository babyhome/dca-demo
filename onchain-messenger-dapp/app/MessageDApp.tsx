import React, { useState, useEffect } from "react";
import { createPublicClient, createWalletClient, custom, http, formatEther, parseEther } from "viem";
import { sepolia } from "viem/chains";
import { Send, MessageSquare, User, RefreshCw, Eye, EyeOff } from "lucide-react";
import * as ct from "@/lib/contract";

interface Message {
    id: bigint;
    sender: string;
    recipient: string;
    content: string;
    timestamp: bigint;
    isRead: boolean;
}

interface User {
    username: string;
    publicKey: string;
    isRegistered: boolean;
    messageCount: bigint;
}


export default function MessageDApp() {
    const [account, setAccount] = useState<string | null>(null);
    const [isConnected, setIsConnected] = useState(false);
    const [isRegistered, setIsRegistered] = useState(false);
    const [username, setUsername] = useState('');
    const [publicKey, setPublicKey] = useState('');
    const [messages, setMessages] = useState<Message[]>([]);
    const [users, setUsers] = useState<string[]>([]);
    const [selectedRecipient, setSelectedRecipient] = useState('');
    const [messageContent, setMessageContent] = useState('');
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');

    // Create clients
    const publicClient = createPublicClient({
        chain: sepolia,
        transport: http()
    });

    const walletClient = typeof window !== 'undefined' && window.ethereum! 
    ? createWalletClient({
        chain: sepolia,
        transport: custom(window.ethereum!)
    })
    : null;

    // Connect wallet
    const connectWallet = async () => {
        try {
            if (!window.ethereum) {
                throw new Error('MetaMask not installed');
            }

            const accounts = await window.ethereum.request({
                method: 'eth_requestAccounts',
            });

            if (accounts.length > 0) {
                setAccount(accounts[0]);
                setIsConnected(true);
                await checkRegistration(accounts[0]);
            }
        } catch (err: unknown) {
            if (err instanceof Error) {
                setError(err.message);
            } else {
                setError('An unknown error occurred');
            }
        }
    };

    // Check if user is registered
    const checkRegistration = async (address: string) => {
        try {
            const user = await publicClient.readContract({
                address: ct.CONTRACT_ADDRESS,
                abi: ct.MESSENGER_ABI,
                functionName: 'getUser',
                args: [address as `0x${string}`],
            }) as User;

            setIsRegistered(user.isRegistered);
            if (user.isRegistered) {
                setUsername(user.username);
                setPublicKey(user.publicKey);
                await loadMessages();
                await loadUsers();
            }

        } catch (err) {
            // User not registered yet
            setIsRegistered(false);
        }
    }

}




