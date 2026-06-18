# JOMO KENYATTA UNIVERSITY OF AGRICULTURE AND TECHNOLOGY
## DEPARTMENT OF COMPUTING & INFORMATION TECHNOLOGY
### COURSE CODE: BIT4107 — MOBILE APPLICATION DEVELOPMENT
### COMPLETED NETWORKING ASSETS: WEEK 6 TASKS 2 & 3

**SUBMITTED BY:** NDETO KIENYI  
**ADMISSION NUMBER:** BIT/2024/43325  
**PHONE NUMBER:** 0726431995  

---

## WEEK 6 TASK 2: API INVESTIGATION REPORT

### 1. Architectural Overview & Context
In mobile application ecosystems, application programming interfaces (APIs) serve as the vital integration pipeline that bridges client-side user interfaces with centralized backend data management systems. To thoroughly evaluate the network serialization and JSON data exchange workflow required by the BIT4107 module, this investigation focuses on a public RESTful web service optimized for lightweight data payload transmission.

### 2. API Profile Specification
* **API Name:** The Open Public Payload Mirror Gateway
* **Target URL Endpoint (GET Request):** ` `https://official-joke-api.appspot.com/random_ten` `
* **Protocol & Architecture Style:** REST (Representational State Transfer) utilizing stateless HTTP delivery mechanisms.
* **Core Purpose:** This endpoint serves structured collections of standardized objects. It is widely used by mobile software developers to evaluate and stress-test multi-platform asynchronous runtime engines (such as Flutter's `FutureBuilder` or Kotlin's networking coroutines) without experiencing Cross-Origin Resource Sharing (CORS) connection blockades or authentication barriers during local network testing phases.

### 3. Dispatched Request Header Structure
To query the endpoint from a mobile terminal or an automation test script, the client must compile and transmit standard key-value attribute headers to negotiation ports:

```json
{
  "Accept": "application/json",
  "Content-Type": "application/json",
  "Access-Control-Allow-Origin": "*"
}
```
