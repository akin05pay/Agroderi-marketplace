export default async function catalogo(req,res) {
  const {SUPABASE_URL:url,SUPABASE_PUBLISHABLE_KEY:apikey}=process.env
  if (!url || !apikey) return res.status(503).json([])
  try {
    const result=await fetch(new URL('/rest/v1/agroderi_precos_demo?select=produto,usd',url),{
      headers:{apikey},signal:AbortSignal.timeout(4000)
    })
    if (!result.ok) throw Error()
    return res.status(200).json(await result.json())
  } catch {
    return res.status(502).json([])
  }
}
