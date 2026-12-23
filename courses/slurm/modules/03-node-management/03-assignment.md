# Independent change · Two service commitments

The short queue must remain usable while cpu02 receives a daemon restart. A standard-queue client already has a long-running, single-core allocation on that host. Another client needs a wide worker during the window. No interruption, forced requeue, partition shutdown or permanent policy change is authorized.

Use the lab methods to establish a bounded workload with start and finish evidence and spare resources. Confirm both queues are healthy first. Consult manuals, automation and the [runbook](runbook.md). Choose how to maintain the worker and how to demonstrate the effect across both partitions. Account for requests that cannot be satisfied during maintenance. If the window closes, explain your safe stopping point.

Provide a private timeline with the original ID, host and exit status, proof of exclusion while capacity remained, successful alternative placements, empty-node authorization evidence, fresh registration and a new successful constrained short job on the serviced host. Demonstrate that the original resource policy and healthy fleet survived. Explain what would invalidate your evidence. Restore the [handoff](02-guided-lab.md#handoff).
