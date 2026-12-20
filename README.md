<div align="center">

<h1>xbar</h1>

<p>
  <a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/xrspec-v2.0.0-4C6A92?style=flat-square"></a>
  <img alt="layer" src="https://img.shields.io/badge/layer-L3b-2E3440?style=flat-square">
</p>

<p><sub>Parameterized M:N register crossbar, address decoder, and reorder buffer on <code>xrabi</code> and <code>xrchan</code>.</sub></p>

</div>

---

### Modules

| File | Purpose |
| :--: | :--: |
| `hwsrc/Fabric.bsv` | Compile-time elaborated address decoder and `RegIf`/`RegTarget` fabric |
| `hwsrc/Xbar.bsv` | Multi-manager crossbar with round-robin arbitration |
| `hwsrc/RobTracker.bsv` | Tagged reorder buffer preserving strict response ordering |

### Verify

```console
$ ran test xbar
```

### License

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
