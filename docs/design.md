# Database assumptions, design decisions, and diagram references

1. The following are a couple assumptions that can be made while designing this project:

2. Each client is assigned a unique ID when registering. 

3. A client may submit multiple flooring requests.

4. Each flooring product is assigned a unique product ID.

5. A flooring product belongs to one flooring category, such as hardwood, laminate, vinyl, tile, etc.

6. Each flooring request must contain at least one room or flooring area.

7. Each requested flooring area must select one desired flooring product.

8. Each flooring request is associated with exactly one client.

9. Each flooring area belongs to exactly one flooring request.

10. A request may receive multiple quotes during a negotiation process.

11. Each quote made is stored to preserve that information.

12. Only one quote can be accepted.

13. The accepted quote is the one that generates a flooring order.

14. Flooring quantities are recorded after installation.

15. Each completed order receives a bill.

16. Bill revisions are stored.

17. A bill may have multiple payment transactions, which allow for partial payments to be made.

18. Customers may submit multiple disputes.

19. The system stores a secure payment token, rather than raw credit card information.

20. A bill may remain unpaid, partially paid, paid, or under dispute. 

21. Each flooring request can contain a maximum of five uploaded photographs. This restriction will be enforced by the website during photo uploads. 
 
