// Gera os contornos do mapa (Natural Earth 1:110m, domínio público, via world-atlas).
import { readFileSync, writeFileSync } from "node:fs";
import { feature } from "topojson-client";
import { geoNaturalEarth1, geoPath } from "d3-geo";

const topo = JSON.parse(readFileSync("node_modules/world-atlas/countries-110m.json"));
const paises = feature(topo, topo.objects.countries).features.filter((f) => f.properties.name !== "Antarctica");
const projecao = geoNaturalEarth1().fitSize([960, 470], { type: "FeatureCollection", features: paises });
const caminho = geoPath(projecao).digits(1);
writeFileSync("web/dados/mapa.json", JSON.stringify(paises.map((f) => [f.properties.name, caminho(f)])));
console.log(`${paises.length} contornos`);
