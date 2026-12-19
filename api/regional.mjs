import {readFileSync} from 'node:fs'
const products=JSON.parse(readFileSync(new URL('../produtos.json',import.meta.url)))
export default async function handler(req,res){
 const product=req.query.product
 if(typeof product!=='string'||!Object.hasOwn(products,product))return res.status(400).json([])
 try{
  const reply=await fetch('https://agroderi.broker/api/v1/regional?product='+encodeURIComponent(product),{signal:AbortSignal.timeout(9000)})
  const data=await reply.json()
  if(!reply.ok||data.product!==product||!Array.isArray(data.rows))throw Error()
  res.setHeader('Cache-Control','public,s-maxage=900,stale-while-revalidate=3600')
  return res.json(data.rows.map(({label,area,day,price,source,unit,stale})=>({label,area,day,price,source,unit,stale})))
 }catch{return res.status(502).json([])}
}
