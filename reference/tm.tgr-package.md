# tm.tgr: 'teal' Modules for Volumetric Tumor Growth Rate

Provides open-source 'teal' modules for interactive volumetric tumor
trajectory review (built on 'plotly') and arm-level tumor growth rate
(TGR) summary tables (built on 'rtables'), along with reusable builders
for glioma and similar solid-tumor studies that can be called without
launching 'shiny'. Subject-level TGR is estimated by ordinary least
squares on log-transformed tumor volume over time and summarized across
treatment arms with t confidence intervals. Tumor growth rate as percent
change in tumor volume is discussed by Ferté et al. (2014)
[doi:10.1158/1078-0432.CCR-13-2098](https://doi.org/10.1158/1078-0432.CCR-13-2098)
and, for IDH-mutant glioma, by Mellinghoff et al. (2023)
[doi:10.1056/NEJMoa2304194](https://doi.org/10.1056/NEJMoa2304194) and
Wen et al. (2023)
[doi:10.1093/neuonc/noad179.1202](https://doi.org/10.1093/neuonc/noad179.1202)
.

## See also

Useful links:

- <https://github.com/ygma-bitc/tm.tgr>

- <https://ygma-bitc.github.io/tm.tgr/>

- Report bugs at <https://github.com/ygma-bitc/tm.tgr/issues>

## Author

**Maintainer**: Yaoguang Ma <ygma0929@gmail.com>

Authors:

- Yaoguang Ma <ygma0929@gmail.com>
