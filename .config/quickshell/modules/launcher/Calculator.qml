import QtQuick

QtObject {
    id: root

    readonly property var constants: ({
            pi: Math.PI,
            e: Math.E,
            tau: 2 * Math.PI,
            phi: (1 + Math.sqrt(5)) / 2,
            deg: Math.PI / 180
        })

    readonly property var functions: ({
            sqrt: Math.sqrt,
            cbrt: Math.cbrt,
            abs: Math.abs,
            round: Math.round,
            floor: Math.floor,
            ceil: Math.ceil,
            trunc: Math.trunc,
            sign: Math.sign,
            sin: Math.sin,
            cos: Math.cos,
            tan: Math.tan,
            asin: Math.asin,
            acos: Math.acos,
            atan: Math.atan,
            sinh: Math.sinh,
            cosh: Math.cosh,
            tanh: Math.tanh,
            log: Math.log10,
            log10: Math.log10,
            log2: Math.log2,
            ln: Math.log,
            exp: Math.exp,
            logb: (x, b) => Math.log(x) / Math.log(b),
            pow: Math.pow,
            atan2: Math.atan2,
            min: Math.min,
            max: Math.max,
            hypot: Math.hypot
        })

    readonly property var variadic: ({
            min: true,
            max: true,
            hypot: true
        })

    // Returns the numeric result, or null if the text is not a calculation
    function evaluate(src) {
        if (src.length > 256)
            return null;

        const s = src.toLowerCase()
            .replace(/×|·/g, "*")
            .replace(/÷/g, "/")
            .replace(/[−–]/g, "-")
            .replace(/\*\*/g, "^")
            .replace(/π/g, "pi")
            .replace(/°/g, "deg")
            .replace(/√\s*(\d+(?:\.\d+)?|\.\d+)/g, "sqrt($1)")
            .replace(/√/g, "sqrt");

        const tokens = [];
        let i = 0;
        while (i < s.length) {
            const c = s[i];
            if (c === " ") {
                i++;
                continue;
            }

            const rest = s.slice(i);

            // Numbers, including scientific notation (1e3, 2.5e-4)
            let m = /^(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?/.exec(rest);
            if (m) {
                tokens.push({
                    t: "num",
                    v: parseFloat(m[0])
                });
                i += m[0].length;
                continue;
            }

            // Identifiers (log2, log10, ...)
            m = /^[a-z]+\d*/.exec(rest);
            if (m) {
                tokens.push({
                    t: "id",
                    v: m[0]
                });
                i += m[0].length;
                continue;
            }

            if ("+-*/%^()!,".includes(c)) {
                tokens.push({
                    t: c
                });
                i++;
                continue;
            }

            return null;
        }

        // Plain numbers and bare words are not calculations
        const hasOp = tokens.some(tk => "+-*/%^!".includes(tk.t) || (tk.t === "id" && root.functions[tk.v] !== undefined));
        if (tokens.length < 2)
            return null;

        let p = 0;
        let pctTerm = false;
        let implicit = false;

        const peek = () => tokens[p];
        const isOp = (...ops) => peek() !== undefined && ops.includes(peek().t);
        const startsOperand = tk => tk !== undefined && (tk.t === "num" || tk.t === "id" || tk.t === "(");

        function factorial(n) {
            if (n < 0 || n !== Math.floor(n) || n > 170)
                throw "fact";
            let r = 1;
            for (let k = 2; k <= n; k++)
                r *= k;
            return r;
        }

        function expr() {
            let v = term();
            while (isOp("+", "-")) {
                const op = tokens[p++].t;
                let r = term();
                // "100 + 10%" means 100 + 10% of 100
                if (pctTerm)
                    r = v * r;
                v = op === "+" ? v + r : v - r;
            }
            return v;
        }

        function term() {
            pctTerm = false;
            let v = unary();
            for (; ; ) {
                if (isOp("*", "/", "%")) {
                    const op = tokens[p++].t;
                    const r = unary();
                    v = op === "*" ? v * r : op === "/" ? v / r : v % r;
                } else if (startsOperand(peek())) {
                    implicit = true;
                    v *= unary();
                } else {
                    break;
                }
                pctTerm = false;
            }
            return v;
        }

        function unary() {
            if (isOp("-")) {
                p++;
                return -unary();
            }
            if (isOp("+")) {
                p++;
                return unary();
            }
            return power();
        }

        function power() {
            const base = postfix();
            if (isOp("^")) {
                p++;
                return Math.pow(base, unary());
            }
            return base;
        }

        function postfix() {
            let v = primary();
            for (; ; ) {
                if (isOp("!")) {
                    p++;
                    v = factorial(v);
                    pctTerm = false;
                } else if (isOp("%") && !startsOperand(tokens[p + 1])) {
                    p++;
                    v = v / 100;
                    pctTerm = true;
                } else {
                    break;
                }
            }
            return v;
        }

        function primary() {
            const tk = tokens[p++];
            if (!tk)
                throw "end";

            if (tk.t === "num")
                return tk.v;

            if (tk.t === "(") {
                const v = expr();
                if (!isOp(")"))
                    throw "paren";
                p++;
                pctTerm = false;
                return v;
            }


            if (tk.t === "id") {
                if (root.constants[tk.v] !== undefined)
                    return root.constants[tk.v];

                const f = root.functions[tk.v];
                if (!f || !isOp("("))
                    throw "id";
                p++;

                const args = [expr()];
                while (isOp(",")) {
                    p++;
                    args.push(expr());
                }
                if (!isOp(")"))
                    throw "paren";
                p++;

                if (root.variadic[tk.v] !== true && args.length !== f.length)
                    throw "arity";

                pctTerm = false;
                return f(...args);
            }

            throw "token";
        }

        try {
            const v = expr();
            if (p !== tokens.length || !isFinite(v))
                return null;
            if (!hasOp && !implicit)
                return null;
            return v === 0 ? 0 : v;
        } catch (e) {
            return null;
        }
    }

    function format(v) {
        return String(parseFloat(v.toPrecision(12)));
    }
}
