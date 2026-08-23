# pi odin skill

I use this [pi](https://pi.dev) skill with smaller, local LLM models to bootstrap their knowledge of the [Odin Programming Language](https://odin-lang.org/) - which is admittedly so niche that it does not deserve a WikiPedia page /sic

(!) Tune your setup by customizing this skill to better fit the model(s) you use! In truth, the most useful parts of my setup for you are really the other extensions and tools listed below! (!)


I use another pi extension of mine, [skilled-labour](https://github.com/jwdevantier/skilled-labour) to shift skill-loading into a tool-call. This makes small models like Qwen 3.6 35B-A3B able to consistently apply skills like this one when relevant, where before, it ignored it.

I also use [Pi Odin Language Overview](https://github.com/jwdevantier/pi.odin.lang.overview) which downloads the [Odin Language Overview](https://odin-lang.org/docs/overview/) page and produces a table-of-contents (TOC) and a markdown version of the document, and provides PI with tools to read the TOC and read any (sub-)section of the document.
This can help the LLM answer niche questions like enumerating the differences between a C and an Odin switch case. Or to clarify how a feature works - useful for models which know little to nothing of Odin.

Finally, I use [Pi Odecl](https://github.com/jwdevantier/pi.odecl) to wrap a tool called [odecl](https://github.com/jwdevantier/odecl) which allows you to list packages, list definitions in packages, look up detailed documentation on a specific definition or search (apropos-style) for partial matches across all packages. This helps the LLM by letting it instantly determine the definition of any struct or enum, the signature of any function and generally to find things in the standard library (and the local project).


Because I don't always use or load these plugins, I only installed `skilled-labour` permanently, and then I launch Pi with a wrapper script I call `pi-odin` whenever I work on Odin code. The wrapper launches pi like so:
```
#!/usr/bin/env sh

exec pi \
    -e ~/repos/odin/odin.lang.overview/ \
        -e ~/repos/odin/pi.odecl/ \
    -e ~/repos/odin/pi.odin.skill
```

