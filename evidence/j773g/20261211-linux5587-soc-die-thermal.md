# J773g SoC die thermal zone verification for Linux #5587

The operator reports that the J773g trial DTB carried Linux `db48226180ad8d11cf3b3a749b49338de6bf0deb`. The SoC die thermal zone registered both trips and all 15 sensor keys. In a 30-second mixed GPU and CPU load, the hottest reported die sensor peaked at 103.7 °C, then fell to 75.3 °C after five seconds. The operator reported zero thermal warnings.

The operator corrected the initial harness verdict. The harness used the passive threshold as the peak cap while the zone reports the hottest sensor. The owner confirmed the peak stayed below the hot trip and that the GPU continued to use PMP cooling decisions. The first [J713 fanless comparison](../j713/20261211-linux5587-fanless-thermal-ab.md) recorded similar peak temperature and sustained scores with higher thermal message counts. The repeat remains open.

[J773g operator correction](https://github.com/aurora-silicon/linux/pull/5587#issuecomment-7605511355)
