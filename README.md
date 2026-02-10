# Linux Networking Labs

## Objective

Understand the fundamentals of Container Networking (Docker/Kubernetes CNI) using Linux networking tools and concepts.

## Overview

This lab series demonstrates how container networking actually works under the hood by building container network concepts from scratch using Linux primitives. By understanding these low-level mechanisms, you'll gain insight into how modern container orchestration platforms like Docker and Kubernetes manage network communication.

## Key Concepts

### 1. Network Namespaces
Network namespaces provide isolated network environments, similar to lightweight virtual machines. Each namespace has its own:
- Network interfaces
- IP addresses
- Routing tables
- Firewall rules

This isolation is the foundation for running multiple containers that can have independent network configurations on the same host.

### 2. Virtual Bridge
A virtual bridge acts as a software switch that connects multiple network interfaces together. It:
- Forwards packets between connected interfaces
- Operates at Layer 2 (Data Link Layer)
- Enables communication between isolated network namespaces
- Simulates a physical network switch in software

### 3. Veth Pairs
Veth (Virtual Ethernet) pairs are virtual network cables that connect two network namespaces. They:
- Create a bidirectional tunnel between namespaces
- Come as interconnected pairs (one end in each namespace)
- Transport packets between isolated network environments
- Enable communication between container and host networks

### 4. NAT (Masquerade)
Network Address Translation (NAT) allows containers with private IP addresses to communicate with external networks:
- Rewrites packet headers to use the host's IP address
- Enables outbound connections from containers to the internet
- The host "masquerades" as the source of container traffic
- Return packets are translated back to container addresses

## Architecture Diagram

```mermaid
graph TB
    subgraph Host["Host Network"]
        eth0["eth0<br/>192.168.1.100"]
        br0["br0 (Bridge)<br/>10.0.0.1"]
        iptables["iptables/NAT<br/>Masquerade"]
    end
    
    subgraph NS1["Network Namespace: red"]
        veth1_ns["veth1<br/>10.0.0.2"]
        app1["Container<br/>Application"]
    end
    
    subgraph NS2["Network Namespace: blue"]
        veth2_ns["veth2<br/>10.0.0.3"]
        app2["Container<br/>Application"]
    end
    
    subgraph Internet["External Network"]
        ext["Internet<br/>8.8.8.8"]
    end
    
    eth0 -->|Host Interface| Host
    br0 -->|Virtual Switch| Host
    iptables -->|NAT Rules| Host
    
    veth1_ns -->|Veth Pair| br0
    veth2_ns -->|Veth Pair| br0
    
    app1 --> veth1_ns
    app2 --> veth2_ns
    
    br0 --> iptables
    iptables -->|Masquerade| eth0
    eth0 -->|Translated Packets| ext
```

## Lab Structure

```
01-ns-bridge-nat/     - Network Namespaces + Bridge + NAT
├── setup.sh          - Set up the lab environment
└── cleanup.sh        - Clean up and remove created resources
```

## Prerequisites

- Linux system with root/sudo access
- Basic understanding of networking (IP addresses, routing)
- Knowledge of bash scripting

## Getting Started

### Lab 01: Network Namespaces with Bridge and NAT

This lab demonstrates how to:
1. Create isolated network namespaces
2. Connect them with a virtual bridge
3. Configure NAT for internet access

**Setup:**
```bash
cd labs/01-ns-bridge-nat/
sudo bash setup.sh
```

**Cleanup:**
```bash
cd labs/01-ns-bridge-nat/
sudo bash cleanup.sh
```

**Verification:**

Run this command to verify internet connectivity from the namespace:
```bash
sudo ip netns exec red ping 8.8.8.8
```

Expected Output:
```
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=114 time=11.0 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=114 time=10.5 ms
...
5 packets transmitted, 5 received, 0% packet loss
```

## Learning Path

1. **Network Namespaces** - Learn namespace isolation
2. **Virtual Bridges** - Understand Layer 2 switching
3. **Veth Pairs** - Connect isolated environments
4. **NAT Configuration** - Enable internet access

## Note
"I explored the core concepts manually first, then used AI to help refactor the commands into a professional script to learn best practices in automation."

## Real-World Applications

These concepts directly translate to:
- **Docker**: Uses namespaces and veth pairs for container networking
- **Kubernetes**: CNI plugins leverage these same primitives
- **Container Runtimes**: containerd, CRI-O, and others build on these foundations

## References

- Linux man pages: `man ip-netns`, `man bridge`, `man iptables`
- Linux Foundation LFS458 (Kubernetes Administration)
- Kubernetes CNI Specification: https://github.com/containernetworking/cni

## License

MIT
