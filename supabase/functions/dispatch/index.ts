import { createClient } from "npm:@supabase/supabase-js@2";
import { JWT } from "npm:google-auth-library@9";

const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  {auth:{persistSession:false,autoRefreshToken:false}});
const secret = Deno.env.get("DISPATCH_SECRET");

Deno.serve(async req => {
  if (req.method !== "POST" || !secret || secret.length < 32 || req.headers.get("x-bubble-dispatch") !== secret) {
    return new Response("Forbidden", {status:403});
  }
  try {
    const service = JSON.parse(Deno.env.get("FCM_SERVICE_ACCOUNT")!);
    const jwt = new JWT({email:service.client_email,key:service.private_key,
      scopes:["https://www.googleapis.com/auth/firebase.messaging"]});
    const {token} = await jwt.getAccessToken();
    if (!token) throw Error();
    const {data:jobs,error} = await db.rpc("claim_notices");
    if(error) throw Error();
    await Promise.all(jobs.map(async (job:{id:string,recipient:string,kind:string,journey_id:string})=>{
      let state = "unconfirmed";
      try {
        const {data:device,error} = await db.from("devices").select("token").eq("user_id",job.recipient).maybeSingle();
        if(error) throw Error();
        if(!device){state="no registered device";return;}
        const current=await db.from("notices").select("id").eq("id",job.id).is("acknowledged_at",null).maybeSingle();
        if(!current.data){state="skipped";return;}
        if(job.kind!=="overdue"){
          const active=await db.from("journeys").select("id").eq("id",job.journey_id).gt("expires_at",new Date().toISOString()).maybeSingle();
          if(!active.data){state="skipped";return;}
        }
        const result=await fetch("https://fcm.googleapis.com/v1/projects/"+encodeURIComponent(service.project_id)+"/messages:send",{
          method:"POST",signal:AbortSignal.timeout(8000),
          headers:{Authorization:"Bearer "+token,"Content-Type":"application/json"},
          body:JSON.stringify({message:{token:device.token,
            notification:{title:"Bubble",body:"Open Bubble and check Twinning for a safety update."},
            android:{ttl:"120s",priority:"high"},
            apns:{headers:{"apns-expiration":String(Math.floor(Date.now()/1000)+120)}}}})
        });
        state=result.ok && (await result.json()).name ? "accepted by FCM" : "rejected by FCM";
      } catch {state="unconfirmed";}
      finally {
        const {error}=await db.from("notices").update({state}).eq("id",job.id);
        if(error)throw Error();
      }
    }));
    return Response.json({processed:jobs.length});
  } catch {return new Response("Dispatch unavailable",{status:503});}
});
