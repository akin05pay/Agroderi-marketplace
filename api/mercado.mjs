async function get(url) {
 const reply=await fetch(url,{signal:AbortSignal.timeout(6500)})
 if(!reply.ok)throw Error()
 return reply.json()
}
export default async function handler(req,res){
 const [gold,fx]=await Promise.all([get('https://api.gold-api.com/price/XAU').catch(()=>null),get('https://api.frankfurter.dev/v1/latest?base=USD').catch(()=>null)])
 res.setHeader('Cache-Control','public,s-maxage=60,stale-while-revalidate=120')
 res.json({gold:gold?.symbol==='XAU'&&gold.currency==='USD'&&gold.price>0?{price:gold.price,date:gold.updatedAt}:null,fx:fx?.base==='USD'?fx:null})
}
