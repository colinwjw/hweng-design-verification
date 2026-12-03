## ALU Opcodes

| Opcode | Op  | Result            |
|--------|-----|-------------------|
| 000    | ADD | a + b             |
| 001    | SUB | a - b             |
| 010    | AND | a & b             |
| 011    | OR  | a \| b            |
| 100    | XOR | a ^ b             |
| 101    | SLT | (a < b) ? 1 : 0   |

## Block diagram

```mermaid
flowchart LR
    A["a[7:0]"] --> ALU
    B["b[7:0]"] --> ALU
    CTRL["ctrl[2:0]"] --> ALU
    ALU["8-bit ALU<br/>(combinational)"] --> R["result[7:0]"]
    ALU --> Z["zero"]
    ALU --> C["carry"]
    ALU --> V["overflow"]
```

## Interface

| Port | Dir | Width | Description |
|---|---|---|---|
| `a` | in | 8 | Operand A |
| `b` | in | 8 | Operand B |
| `ctrl` | in | 3 | Operation select |
| `result` | out | 8 | Operation result |
| `zero` | out | 1 | High when `result == 0` |
| `carry` | out | 1 | Carry out of bit 7 (ADD/SUB only, else 0) |
| `overflow` | out | 1 | Signed overflow (ADD/SUB only, else 0) |

## Operations

| `ctrl` | Op | `result` |
|---|---|---|
| `000` | ADD | $a + b$ |
| `001` | SUB | $a - b$ |
| `010` | AND | $a \land b$ |
| `011` | OR | $a \lor b$ |
| `100` | XOR | $a \oplus b$ |
| `101` | SLT | $1$ if $a <_{signed} b$, else $0$ |
| `110`, `111` | — | $0$ (default) |

## Flags

- **Zero:** $Z = (\text{result} = 0)$
- **Carry:** $C = \text{sum}[8]$, where $\text{sum}$ is the 9-bit result of $\{0, a\} \pm \{0, b\}$
- **Overflow (ADD):** $V = (a_7 = b_7) \land (r_7 \neq a_7)$
- **Overflow (SUB):** $V = (a_7 \neq b_7) \land (r_7 \neq a_7)$
