# Linux #5720 compute recovery on J873g

The author tested exact Linux `7d9c20999e826f3708b7ef8f4d11ad3bd2693b8e` on J873g (M6, T8152, G18G B1) with firmware 27.2. After the first-generation watchdog recovery, the pool advanced and the follow-up compute basic suite passed 80 of 82 selected cases, with zero failures or unexpected busy or unready errors.

After a separate context-switch recovery with a background client active, 80 compute basic, 441 occlusion-query and 1,423 single-queue event cases passed. The author reported zero failures or unexpected busy or invalid-argument errors in that arm. [Author validation](https://github.com/aurora-silicon/linux/pull/5720)
