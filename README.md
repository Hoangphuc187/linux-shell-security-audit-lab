# 🛡️ Shells, Scripts & Macros Security — Command Injection Defense & Linux Audit Tool

[![Platform](https://img.shields.io/badge/Platform-Kali_Linux_%7C_Bash_Shell-557C94?style=flat-square&logo=kalilinux&logoColor=white)](https://www.kali.org/)
[![Focus](https://img.shields.io/badge/Focus-OS_Command_Injection_%26_System_Auditing-critical?style=flat-square)](#)
[![Defense](https://img.shields.io/badge/Defense-Regex_Allowlisting_%7C_Least_Privilege-success?style=flat-square)](#)
[![Course](https://img.shields.io/badge/Course-OS_%26_PL_Security_(ATHDHNNLT)-blue?style=flat-square)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](LICENSE)

> 🎓 **Academic Cybersecurity Project — Đồ án môn An Toàn Hệ Điều Hành & Ngôn Ngữ Lập Trình (HUTECH | 2025–2026)**  
> **Đề tài:** *Shells, Scripts and Macros — Phân tích lỗ hổng Command Injection, Phòng thủ Input Validation và Xây dựng Công cụ Kiểm toán Bảo mật Linux*  
> **Giảng viên hướng dẫn (GVHD):** ThS. Nguyễn Trọng Hồng Phước  
> **Nhóm thực hiện (Lớp `22DTHA1`):**  
> • **Tiêu Hoàng Phúc** (`2280602483`) — Phân tích đề tài, quay video demo tấn công & phòng thủ, hình minh họa, viết Chương 1 & 2  
> • **Nguyễn Nam Trường** (`2280603491`) — Xây dựng `vuln.sh` & `secure_audit.sh`, thực nghiệm & viết Chương 3  
> • **Nguyễn Phú Đạt** (`2280619006`) — Slides, thiết kế & phát triển `pro_audit.sh`, xử lý log và báo cáo  
> • **Nguyễn Lê Minh Trí** (`2280603366`) — Hình minh họa thực nghiệm, viết Chương 4, hoàn thiện báo cáo  
>
> 🔗 **Quick Links (Tài liệu & Video Demo trực tiếp):**  
> 🎬 [**Watch Live Demo Video (`DemoATHDHNNLT.mp4`)**](https://drive.google.com/file/d/1fCtNKvpjVm2XHKpoj60MZucFgcZv7isH/view?usp=sharing) &nbsp;|&nbsp; 📁 [**Google Drive Project Folder**](https://drive.google.com/drive/folders/1KDwP8QfiBjISXZkuW3w83Ap39VCNORob) &nbsp;|&nbsp; 📘 [**Báo cáo PDF**](docs/BaoCao_ATHDHNNLT.pdf) &nbsp;|&nbsp; 📝 [**Báo cáo Word (.DOCX)**](docs/BaoCao_ATHDHNNLT.docx) &nbsp;|&nbsp; 📋 [**Bảng phân công**](docs/Bangphancongviec.docx)

---

## 📌 Overview / Tổng quan

Automation features across operating systems—**Shells, Shell Scripts, and Office Macros**—provide immense operational efficiency but also expand the attack surface when user input, permissions, or dynamic execution are mishandled.

This project combines **theoretical security analysis** (Shell architecture, Shellshock, VBA Macros risks, OWASP Command Injection, Principle of Least Privilege) with **three progressive hands-on Kali Linux experiments**:
1. **`vuln.sh` (Attack Lab):** Demonstrates an intentional **OS Command Injection** flaw caused by passing unsanitized input into `eval`.
2. **`secure_audit.sh` (Defense Lab):** Eliminates `eval` and enforces strict **Regex Allowlist Input Validation** to block command separators (`;`, `|`, `&&`, `$()`, backticks).
3. **`pro_audit.sh` (Audit & Monitoring Tool):** An interactive Bash CLI security auditing tool that scans Linux directories, classifies permission risks (**`HIGH`**, **`MEDIUM`**, **`INFO`**), writes timestamped logs (`audit.log`), and generates structured reports (`report.txt`).

Đồ án kết hợp **phân tích lý thuyết bảo mật** về Shells, Scripts và Macros (cơ chế xử lý lệnh, rủi ro Command Injection, lỗi phân quyền, Macros VBA độc hại, nguyên tắc quyền tối thiểu POLP) cùng **3 bài thực nghiệm trực tiếp trên Kali Linux**:
* **Thực nghiệm 1 (`vuln.sh`):** Minh họa khai thác **Command Injection** qua chuỗi `.; whoami` khi script dùng `eval` không lọc đầu vào.
* **Thực nghiệm 2 (`secure_audit.sh`):** Phòng chống triệt để bằng loại bỏ `eval` và kiểm tra đầu vào theo **Allowlist Regex**.
* **Thực nghiệm 3 (`pro_audit.sh`):** Triển khai công cụ **Kiểm toán & Giám sát bảo mật CLI** phát hiện tệp quyền `777`/world-writable (`HIGH`), tệp thực thi (`MEDIUM`), thống kê (`INFO`), ghi log theo timestamp (`audit.log`) và xuất báo cáo (`report.txt`).

---

## 🏗️ Security Lab Workflow / Quy trình thực nghiệm

```mermaid
flowchart TD
    U["User / Tester Input<br/>e.g. '.; whoami' or '.'"] --> E1["Lab 1: vuln.sh<br/>Uses eval without validation"]
    U --> E2["Lab 2: secure_audit.sh<br/>Regex Allowlist ^[a-zA-Z0-9._/-]+$"]
    U --> E3["Lab 3: pro_audit.sh<br/>Interactive Audit & Monitoring Tool"]

    E1 --> R1["❌ Command Injection Exploited<br/>Lists directory AND runs 'whoami'"]
    E2 --> R2["✅ Attack Blocked<br/>'[ERROR] Invalid input!' logged"]
    E3 --> R3["🛡️ Risk Classification & Reporting"]
    R3 --> H["[HIGH] World-writable files (-perm -0002)"]
    R3 --> M["[MEDIUM] Executable files (-executable)"]
    R3 --> I["[INFO] Total files + audit.log + report.txt"]
```

---

## 🧪 Hands-On Experiments & Results / Kết quả 3 Thực nghiệm trên Kali Linux

### 1️⃣ Experiment 1 — OS Command Injection (`scripts/vuln.sh`)
* **Vulnerability:** Passing raw user input directly to `eval "ls $dir"` without sanitization.
* **Exploit Payload:** `.; whoami`
* **Result:** The `;` command separator terminates `ls .` and immediately executes `whoami`, exposing the current OS user (`naikerzero`). If run with `sudo`/`root`, this yields full privilege compromise.

<p align="center">
  <img src="docs/images/01_vuln_command_injection.png" alt="Command Injection exploit in vuln.sh" width="760"/><br/>
  <sub><b>Figure 1:</b> Exploiting OS Command Injection in <code>vuln.sh</code> using payload <code>.; whoami</code>.</sub>
</p>

---

### 2️⃣ Experiment 2 — Defense via Regex Allowlisting (`scripts/secure_audit.sh`)
* **Mitigation:** Removed `eval` completely, double-quoted all path variables (`"$dir"`), and enforced strict allowlist regex validation (`^[a-zA-Z0-9._/-]+$`), blocking shell metacharacters (`;`, `|`, `&`, `$`, `` ` ``, spaces).
* **Test Payload:** Re-testing `.; whoami`
* **Result:** Immediately rejected with `[ERROR] Invalid input!` — no injected command is executed.

<p align="center">
  <img src="docs/images/02_secure_input_validation.png" alt="Command Injection blocked in secure_audit.sh" width="760"/><br/>
  <sub><b>Figure 2:</b> <code>secure_audit.sh</code> blocks payload <code>.; whoami</code> using allowlist input validation.</sub>
</p>

---

### 3️⃣ Experiment 3 — Secure System Audit & Monitoring Tool (`scripts/pro_audit.sh`)

Interactive CLI tool providing 4 core operations:
1. **Scan Directory** — Validates directory path, inspects file permissions, and classifies findings by severity.
2. **View Logs** — Displays timestamped audit events and rejected invalid inputs from `audit.log`.
3. **View Report** — Displays the latest security summary from `report.txt`.
4. **Exit** — Cleanly terminates the session.

#### Risk Classification Matrix

| Severity | Detection Rule (`find`) | Security Meaning |
|---|---|---|
| 🔴 **`[HIGH]`** | World-writable files (`-type f -perm -0002`, e.g., `chmod 777`) | Any local user can modify the file → tampering & privilege escalation risk |
| 🟡 **`[MEDIUM]`** | Executable files (`-type f -executable`) | Review unexpected binaries or scripts in sensitive directories |
| 🔵 **`[INFO]`** | Total file count & scan timestamps | Baseline inventory and post-incident audit trail |

<table>
  <tr>
    <td align="center">
      <img src="docs/images/03_pro_audit_menu.png" alt="pro_audit.sh CLI menu" width="420"/><br/>
      <sub><b>Figure 3:</b> Interactive CLI Menu (<code>pro_audit.sh</code>)</sub>
    </td>
    <td align="center">
      <img src="docs/images/04_pro_audit_scan_result.png" alt="Directory scan and risk classification" width="420"/><br/>
      <sub><b>Figure 4:</b> Directory Scan &amp; Risk Classification (HIGH / MEDIUM / INFO)</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/images/05_pro_audit_report.png" alt="Generated security report" width="420"/><br/>
      <sub><b>Figure 5:</b> Generated Security Report (<code>report.txt</code>)</sub>
    </td>
    <td align="center">
      <img src="docs/images/06_pro_audit_logs.png" alt="Timestamped audit logs" width="420"/><br/>
      <sub><b>Figure 6:</b> Timestamped System Audit Trail (<code>audit.log</code>)</sub>
    </td>
  </tr>
</table>

---

## 📂 Repository Structure / Cấu trúc thư mục

```text
linux-shell-security-audit-lab/
├── scripts/
│   ├── vuln.sh                         # Lab 1: Vulnerable script (educational Command Injection demo)
│   ├── secure_audit.sh                 # Lab 2: Hardened script with Regex allowlist validation
│   └── pro_audit.sh                    # Lab 3: Full interactive Audit & Monitoring CLI tool
├── samples/
│   ├── sample_audit.log                # Sample timestamped audit log
│   └── sample_report.txt               # Sample generated security report
├── docs/
│   ├── BaoCao_ATHDHNNLT.pdf            # Full project report (PDF - viewable on GitHub)
│   ├── BaoCao_ATHDHNNLT.docx           # Editable Word report
│   ├── Bangphancongviec.docx           # Team task distribution sheet
│   └── images/                         # Kali Linux lab screenshots (Figures 1–6)
├── .gitattributes                      # Enforces LF line endings for *.sh Bash scripts
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🚀 Quick Start (Kali Linux / Ubuntu / WSL)

```bash
# 1. Clone the repository
git clone https://github.com/Hoangphuc187/linux-shell-security-audit-lab.git
cd linux-shell-security-audit-lab

# 2. Make the lab scripts executable
chmod +x scripts/vuln.sh scripts/secure_audit.sh scripts/pro_audit.sh

# 3. (Optional) Create a dummy world-writable file in a sandbox directory to test [HIGH] alerts
mkdir -p lab_sandbox && touch lab_sandbox/test.txt && chmod 777 lab_sandbox/test.txt

# 4. Run Experiment 1 (Vulnerable demo — try entering: .; whoami)
./scripts/vuln.sh

# 5. Run Experiment 2 (Secure validation — try entering: .; whoami)
./scripts/secure_audit.sh

# 6. Run Experiment 3 (Interactive Audit & Monitoring Tool — scan 'lab_sandbox' or '.')
./scripts/pro_audit.sh
```

> ⚠️ **Educational Disclaimer:** `scripts/vuln.sh` contains an intentional Command Injection vulnerability strictly for academic demonstration inside isolated virtual lab environments (e.g., Kali Linux VM). Never deploy vulnerable scripts on production hosts.

---

## 📜 License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) for details.
