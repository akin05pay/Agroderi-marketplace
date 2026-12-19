export default async function freight(req,res){
 const token=process.env.MELHOR_ENVIO_TOKEN,contact=process.env.MELHOR_ENVIO_CONTATO
 res.setHeader('Cache-Control','no-store')
 if(req.method!=='POST')return res.status(405).end()
 if(!token||!contact)return res.status(503).json({message:'Integração Melhor Envio sem credenciais. Informe uma cotação manual.'})
 const {from,to,width,height,length,weight,insurance_value}=req.body||{}
 if(![from,to].every(c=>typeof c==='string'&&/^\d{8}$/.test(c))||![width,height,length,weight].every(n=>Number.isFinite(n)&&n>0&&n<=1000)||!Number.isFinite(insurance_value)||insurance_value<0)return res.status(400).json({message:'Confira CEPs, dimensões, peso e valor declarado.'})
 try{
  const reply=await fetch('https://melhorenvio.com.br/api/v2/me/shipment/calculate',{
   method:'POST',signal:AbortSignal.timeout(9000),headers:{Authorization:'Bearer '+token,'User-Agent':'Agroderi Marketplace ('+contact+')','Content-Type':'application/json',Accept:'application/json'},
   body:JSON.stringify({from:{postal_code:from},to:{postal_code:to},products:[{id:'1',quantity:1,width,height,length,weight,insurance_value}]})
  })
  if(!reply.ok)throw Error()
  const services=await reply.json()
  return res.json(services.filter(s=>!s.error&&Number(s.price)>0).map(s=>({service:s.company.name+' '+s.name,price:Number(s.price),days:s.delivery_time})))
 }catch{return res.status(502).json({message:'Sem resposta da transportadora. Tente novamente ou informe a tarifa.'})}
}
