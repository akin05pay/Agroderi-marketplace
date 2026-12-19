export default function config(req,res){
 const {SUPABASE_URL:url,SUPABASE_PUBLISHABLE_KEY:key}=process.env
 if(url!=='https://vdlmabavnssdphgqodvk.supabase.co'||!key?.startsWith('sb_publishable_'))return res.status(503).json({})
 return res.json({url,key})
}
