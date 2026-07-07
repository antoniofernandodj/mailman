function init()
    ctx.metodo = "GET"
    ctx.metodos = '["GET","POST","PUT","PATCH","DELETE"]'
    ctx.url = "https://api.ipify.org?format=json"
    ctx.headers_texto = ""
    ctx.body_texto = ""
    ctx.status = "pronto"
    ctx.resposta = ""
end

function set_metodo(v: string): ()
    ctx.metodo = v
end

function set_url(v: string): ()
    ctx.url = v
end

function set_headers(v: string): ()
    ctx.headers_texto = v
end

function set_body(v: string): ()
    ctx.body_texto = v
end

-- Lê "Chave: Valor" por linha e monta a tabela de cabeçalhos para o fetch.
local function parse_headers(texto: string): ()
    local headers = {}
    for linha in texto:gmatch("[^\r\n]+") do
        local chave, valor = linha:match("^%s*([^:]+):%s*(.*)$")
        if chave then
            headers[chave] = valor
        end
    end
    return headers
end

function enviar(): ()
    ctx.status = "enviando..."
    ctx.resposta = ""

    local opts = { method = ctx.metodo, headers = parse_headers(ctx.headers_texto) }
    if ctx.metodo ~= "GET" and ctx.body_texto ~= "" then
        opts.body = ctx.body_texto
    end

    local res = fetch(ctx.url, opts)
    if res.ok then
        ctx.status = "ok (" .. res.status .. ")"
        ctx.resposta = res.body
    else
        ctx.status = "falhou (" .. tostring(res.status) .. ")"
        ctx.resposta = res.error ~= "" and res.error or "(sem corpo)"
    end
end
