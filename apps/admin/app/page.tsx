const modules = [
  { name: "Mobile clients", status: "Prototype", detail: "Flutter app shell and local data" },
  { name: "API service", status: "Development", detail: "FastAPI with SQLite development store" },
  { name: "AI runtime", status: "Not connected", detail: "No production model inference yet" },
  { name: "Synchronization", status: "Planned", detail: "Versioned sync and conflict policy" },
];

export default function Home() {
  return (
    <main style={{maxWidth:980,margin:"48px auto",padding:24,fontFamily:"system-ui"}}>
      <p style={{color:"#64748b",letterSpacing:2}}>AURORA / CONTROL PLANE</p>
      <h1 style={{fontSize:42,marginBottom:8}}>Platform overview</h1>
      <p style={{color:"#475569",marginBottom:32}}>
        Development dashboard. Status is descriptive and is not connected to production telemetry.
      </p>
      <section style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(220px,1fr))",gap:16}}>
        {modules.map((item)=><article key={item.name} style={{border:"1px solid #e2e8f0",borderRadius:16,padding:20}}>
          <h2 style={{fontSize:18}}>{item.name}</h2><p style={{fontWeight:600}}>{item.status}</p>
          <p style={{color:"#64748b"}}>{item.detail}</p>
        </article>)}
      </section>
      <p style={{marginTop:40,color:"#64748b",fontSize:13}}>AURORA 0.2 · Static development console</p>
    </main>
  );
}
