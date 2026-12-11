# J473 saved USB root comparison

Two restored boots of saved Linux `a83e69cc592b` used matching kernel command lines. One reached six USB host roots by 880 seconds. The other had four roots at 907 seconds, with port 0 in device role. Its journal recorded four initial USB root registrations and zero USB root disconnects or Thunderbolt peer retries through 1,858 seconds. The 2,179-second sample still showed four roots.

In the earlier `eb9e415e3b1f` one-shot smoke run, the saved baseline had six roots before and after wake with both ports in host role. The trial had four before and after wake with port 0 in device role. The three attached devices remained on buses 1 and 2. A comparison with a known device on each intended controller under matched roles remains open. [Guarded smoke evidence](20261212-edge-c12120700-eb9e415e.log)
