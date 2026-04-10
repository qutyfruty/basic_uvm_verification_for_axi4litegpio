# Verificare UVM pentru AXI4-Lite GPIO / UVM Verification for AXI4-Lite GPIO

---

## Română

### Descriere Proiect
Acest proiect a fost dezvoltat în cadrul unei materii introductive de **Verificare Funcțională**. Deși este un proiect cu o complexitate simplă, obiectivul său principal a fost înțelegerea arhitecturii și a conceptelor de bază din **Universal Verification Methodology (UVM)**.

Mediul de verificare (Testbench-ul) este construit pentru a testa un IP de tip **AXI GPIO** (General Purpose I/O) care comunică folosind protocolul standard **AXI4-Lite**. Realizarea acestui proiect m-a ajutat să înțeleg cum circulă datele într-un testbench UVM (de la generarea stimulilor, la interacțiunea cu design-ul și verificarea automată a rezultatelor).

În cadrul proiectului, am dezvoltat și rafinat următoarele componente specifice UVM:

* **UVM Driver:**
    * Am implementat logica de tranzacție respectând cu strictețe diagramele de timp și protocolul AXI4-Lite.
    * Am gestionat mecanismul de handshake `VALID` / `READY` pentru operațiile de citire (READ) și scriere (WRITE) pe canalele specifice AXI4-Lite (Address, Data, Response).
* **UVM Monitor:**
    * Am creat un monitor pasiv care eșantionează complet sincron (pe frontul crescător al ceasului) semnalele de pe magistrală.
    * Monitorul colectează datele de pe interfața virtuală și publică tranzacțiile printr-un `analysis_port` către Scoreboard.
* **UVM Scoreboard (cu Reference Model):**
    * Am dezvoltat un model de referință pentru registrele `GPIO_DATA` și `GPIO_TRI`.
    * Am implementat o logică de predicție care face diferența între biții configurați ca OUTPUT și cei configurați ca INPUT, testând corectitudinea datelor citite.
    * Am adăugat controale de integritate folosind `$isunknown()` pentru a capta și raporta stările nedefinite de tip `X` sau `Z`.
* **Functional Coverage:**
    * Am definit un `covergroup` detaliat (cu opțiunea `per_instance`) pentru a monitoriza operațiile de Read/Write și Cross Coverage pe adrese.
    * Am definit bins specifice pentru date (ex. `0xFFFFFFFF`, `0x00000000`, pattern-uri alternante).

### 🎓 Concepte UVM asimilate
* **Arhitectura Testbench-ului:** Ierarhia UVM.
* **Mecanismele UVM:** Utilizarea fazelor de simulare (`build_phase`, `run_phase`), înregistrarea componentelor cu factory (`uvm_component_utils`) și porturile TLM pentru comunicare.
* **Conexiunea cu DUT-ul:** Folosirea interfețelor virtuale (`virtual interface`) și a `uvm_config_db`.

---

## English

### 📖 Project Description
This project was developed as part of an introductory **Functional Verification** course. While the project complexity is relatively simple, the primary goal was mastering the architecture and core concepts of the **Universal Verification Methodology (UVM)**.

The Verification Environment (Testbench) is designed to verify an **AXI GPIO** (General Purpose I/O) IP communicating via the **AXI4-Lite** protocol. Completing this project provided hands-on experience with UVM data flow—from stimulus generation to DUT interaction and automated result checking.

I developed and refined the following UVM components:

* **UVM Driver:**
    * Implemented transaction driving logic strictly adhering to AXI4-Lite timing diagrams.
    * Managed the `VALID` / `READY` handshake mechanism for READ and WRITE operations across AXI4-Lite channels (Address, Data, Response).
* **UVM Monitor:**
    * Created a passive monitor that samples bus signals synchronously (on the rising clock edge) to avoid glitches.
    * Collected data from the virtual interface and broadcasted transactions via `analysis_port` to the Scoreboard.
* **UVM Scoreboard (with Reference Model):**
    * Developed a reference model for `GPIO_DATA` and `GPIO_TRI` registers.
    * Implemented prediction logic to distinguish between bits configured as OUTPUT vs. INPUT.
    * Added sanity checks using `$isunknown()` to capture and report undefined states (`X` or `Z`).
* **Functional Coverage:**
    * Defined a detailed `covergroup` (with `per_instance` option) to monitor Read/Write operations and Address Cross Coverage.
    * Defined specific data bins (e.g., `0xFFFFFFFF`, `0x00000000`, alternating patterns).

### 🎓 Acquired UVM Skills
* **Testbench Architecture:** UVM Hierarchy.
* **UVM Mechanisms:** Simulation phases (`build_phase`, `run_phase`), factory registration, and TLM communication.
* **DUT Connectivity:** Working with `virtual interfaces` and `uvm_config_db` to bridge static hardware modules and dynamic software classes.