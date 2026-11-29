/* ===== Pantalla de resultado de la simulación ===== */

import { useEffect, useRef, useState } from 'react';
import { useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { ApiError, descargarReportePdf } from '@/api/cliente';
import { usePlanDetalle } from '@/hooks/usePlanDetalle';
import { useSimulacion } from '@/hooks/useSimulacion';
import { Banner } from '@/componentes/Banner';
import { Boton } from '@/componentes/Boton';
import { Kpis } from '@/componentes/Kpis';
import { MapaCorrelativas } from '@/componentes/MapaCorrelativas';
import { Pestanas } from '@/componentes/Pestanas';
import { TablaResultado } from '@/componentes/TablaResultado';
import {
  IconoFlecha,
  IconoImpresora,
  IconoInfo,
} from '@/componentes/Iconos';

export function Resultado() {
  const { legajo, planOrigen, planDestino } = useParams<{
    legajo: string;
    planOrigen: string;
    planDestino: string;
  }>();
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const { mutate, data, error, isPending } = useSimulacion();
  const [descargando, setDescargando] = useState(false);
  const [errorPdf, setErrorPdf] = useState<string | null>(null);
  const ultimaSimulacion = useRef<string | null>(null);

  // Pestaña activa: informe por defecto, mapa con ?vista=mapa.
  const vista = searchParams.get('vista') === 'mapa' ? 'mapa' : 'informe';

  useEffect(() => {
    if (!legajo || !planOrigen || !planDestino) return;
    const clave = `${legajo}/${planOrigen}/${planDestino}`;
    if (ultimaSimulacion.current === clave) return;
    ultimaSimulacion.current = clave;
    mutate({
      legajo,
      codigoPlanOrigen: planOrigen,
      codigoPlanDestino: planDestino,
    });
  }, [legajo, planOrigen, planDestino, mutate]);

  const reintentar = () => {
    if (!legajo || !planOrigen || !planDestino) return;
    mutate({
      legajo,
      codigoPlanOrigen: planOrigen,
      codigoPlanDestino: planDestino,
    });
  };

  const errorApi = error instanceof ApiError ? error : null;
  const mensajeError = errorApi
    ? errorApi.message
    : error
      ? 'Ocurrió un error inesperado.'
      : null;

  const resultado = data?.body ?? null;

  const planDetalle = usePlanDetalle(
    planDestino ?? null,
    vista === 'mapa' && !!resultado
  );

  const errorPlan =
    planDetalle.error instanceof ApiError ? planDetalle.error : null;
  const mensajePlan = planDetalle.error
    ? (errorPlan?.message ?? 'No se pudo cargar el plan de estudios.')
    : null;

  const cambiarVista = (nueva: string) => {
    const params = new URLSearchParams(searchParams);
    if (nueva === 'informe') params.delete('vista');
    else params.set('vista', nueva);
    setSearchParams(params, { replace: true });
  };

  // Genera el PDF; el backend recalcula la simulación en el servidor.
  const descargarPdf = async () => {
    if (!legajo || !planOrigen || !planDestino) return;
    setErrorPdf(null);
    setDescargando(true);
    try {
      const blob = await descargarReportePdf(legajo, planOrigen, planDestino);
      const url = URL.createObjectURL(blob);
      const enlace = document.createElement('a');
      enlace.href = url;
      enlace.download = `simulacion-${planOrigen}-a-${planDestino}.pdf`;
      document.body.appendChild(enlace);
      enlace.click();
      enlace.remove();
      URL.revokeObjectURL(url);
    } catch (e) {
      setErrorPdf(
        e instanceof ApiError ? e.message : 'No se pudo generar el PDF.'
      );
    } finally {
      setDescargando(false);
    }
  };

  return (
    <div className="mx-auto max-w-[1280px] px-4 pt-6 pb-7 sm:px-8 sm:pt-9">
      <button
        type="button"
        onClick={() => navigate('/')}
        className="mb-5 inline-flex items-center gap-1.5 text-[0.85rem] font-medium text-blue transition-opacity duration-150 ease-out hover:underline active:opacity-70"
      >
        <IconoFlecha className="h-4 w-4 rotate-180" />
        Volver a la selección
      </button>

      <h1 className="mb-2 font-sans text-[clamp(1.45rem,2.4vw,1.95rem)] font-bold tracking-[-0.01em] text-ink">
        Resultado de la simulación
      </h1>

      {resultado && (
        <p className="mb-7 flex flex-wrap items-center gap-2 text-[0.92rem] text-muted">
          <span className="font-semibold text-ink">
            {resultado.planOrigen.carrera}
          </span>
          <span className="text-[0.78rem]">
            Plan {resultado.planOrigen.codigo}
          </span>
          <IconoFlecha className="h-4 w-4 text-blue" />
          <span className="font-semibold text-ink">
            {resultado.planDestino.carrera}
          </span>
          <span className="text-[0.78rem]">
            Plan {resultado.planDestino.codigo}
          </span>
        </p>
      )}

      {isPending && (
        <div
          className="card flex items-center justify-center gap-3 p-10 text-muted"
          role="status"
          aria-live="polite"
        >
          <span className="spinner" aria-hidden="true" />
          Calculando la simulación…
        </div>
      )}

      {mensajeError && !isPending && (
        <>
          <Banner variant="warn" className="banner-entrada" icono={<IconoInfo />}>
            {mensajeError}
          </Banner>
          <div className="flex flex-wrap gap-3">
            <Boton onClick={reintentar}>Reintentar</Boton>
            <Boton variant="secundario" onClick={() => navigate('/')}>
              Volver
            </Boton>
          </div>
        </>
      )}

      {resultado && !isPending && (
        <div className="resultado-entrada space-y-5">
          <Pestanas
            pestanas={[
              { id: 'informe', etiqueta: 'Informe de equivalencias' },
              {
                id: 'mapa',
                etiqueta: (
                  <>
                    Mapa de correlativas
                    <span className="tab-extra"> (Plan de carrera)</span>
                  </>
                ),
              },
            ]}
            activa={vista}
            onChange={cambiarVista}
          />

          <div
            role="tabpanel"
            id="panel-informe"
            aria-labelledby="tab-informe"
            hidden={vista !== 'informe'}
            className="space-y-5"
          >
              <Kpis
                kpis={[
                  {
                    valor: resultado.resumen.materiasReconocidas,
                    etiqueta: 'Materias reconocidas',
                  },
                  {
                    valor: resultado.resumen.aprobadas,
                    etiqueta: 'Aprobadas',
                  },
                  {
                    valor: resultado.resumen.pendientesDeFinal,
                    etiqueta: 'Con final pendiente',
                  },
                  {
                    valor: resultado.resumen.pendientesDeCursado,
                    etiqueta: 'Pendientes de cursado',
                  },
                ]}
              />

              {/* Título intermedio del plan ORIGEN: solo aparece si la
                  carrera actual lo tiene definido. */}
              {resultado.tituloIntermedioOrigen && (
                <div className="card border-[#f0d48a] bg-[#fff8e8]">
                  <div className="flex items-start gap-3">
                    <IconoInfo className="mt-0.5 h-5 w-5 shrink-0 text-[#8a6d1f]" />
                    <div className="min-w-0 flex-1">
                      <h2 className="m-0 text-[1rem] font-semibold text-ink">
                        Título intermedio de tu plan de origen
                      </h2>
                      <p className="m-0 mt-1 text-[0.875rem] text-muted">
                        {resultado.tituloIntermedioOrigen.restantes > 0
                          ? `Te faltan ${resultado.tituloIntermedioOrigen.restantes} materias para obtener el título intermedio de tu plan actual: ${resultado.tituloIntermedioOrigen.nombre}.`
                          : `Ya tenés completo el título intermedio de tu plan actual: ${resultado.tituloIntermedioOrigen.nombre}.`}
                      </p>
                      {resultado.tituloIntermedioOrigen.pendientes.length > 0 && (
                        <details className="mt-2">
                          <summary className="cursor-pointer select-none text-[0.8rem] font-semibold text-[#8a6d1f]">
                            Ver las {resultado.tituloIntermedioOrigen.pendientes.length} materias pendientes
                          </summary>
                          <ul className="m-0 mt-2 list-disc pl-5 text-[0.8rem] text-muted">
                            {resultado.tituloIntermedioOrigen.pendientes.map((m) => (
                              <li key={m.codigo} className="[overflow-wrap:anywhere]">
                                {m.codigo} — {m.nombre}
                              </li>
                            ))}
                          </ul>
                        </details>
                      )}
                    </div>
                  </div>
                </div>
              )}

              {resultado.resumen.tituloIntermedio.total > 0 && (
              <div className="card">
                <div className="mb-2 flex flex-wrap items-baseline justify-between gap-2">
                  <h2 className="m-0 text-[1rem] font-semibold text-ink">
                    Avance del título intermedio en tu plan de destino
                  </h2>
                  <span className="text-[0.85rem] text-muted tabular-nums">
                    {resultado.resumen.tituloIntermedio.aprobadas} de{' '}
                    {resultado.resumen.tituloIntermedio.total} materias ·{' '}
                    {resultado.resumen.tituloIntermedio.avance}%
                  </span>
                </div>
                <div className="h-2.5 w-full overflow-hidden rounded-full bg-[#e9edf3]">
                  <div
                    className="h-full rounded-full bg-blue transition-[width] duration-300 ease-out motion-reduce:transition-none"
                    style={{
                      width: `${resultado.resumen.tituloIntermedio.avance}%`,
                    }}
                  />
                </div>
              </div>
              )}

              <TablaResultado items={resultado.items} />

              {resultado.optativasSinCorrespondencia.length > 0 && (
                <div className="card">
                  <h2 className="m-0 mb-2 text-[1rem] font-semibold text-ink">
                    Optativas aprobadas sin correspondencia
                  </h2>
                  <ul className="m-0 list-disc pl-5 text-[0.875rem] text-muted">
                    {resultado.optativasSinCorrespondencia.map((m) => (
                      <li key={m.codigo} className="[overflow-wrap:anywhere]">
                        {m.codigo} — {m.nombre}
                      </li>
                    ))}
                  </ul>
                </div>
              )}
          </div>

          <div
            role="tabpanel"
            id="panel-mapa"
            aria-labelledby="tab-mapa"
            hidden={vista !== 'mapa'}
            className="space-y-5"
          >
            {vista === 'mapa' && (
              <>
                {planDetalle.isLoading && (
                  <div
                    className="card flex items-center justify-center gap-3 p-10 text-muted"
                    role="status"
                    aria-live="polite"
                  >
                    <span className="spinner" aria-hidden="true" />
                    Cargando el plan de estudios…
                  </div>
                )}

                {mensajePlan && !planDetalle.isLoading && (
                  <>
                    <Banner variant="warn" icono={<IconoInfo />}>
                      {mensajePlan}
                    </Banner>
                    <div>
                      <Boton
                        variant="secundario"
                        onClick={() => planDetalle.refetch()}
                      >
                        Reintentar
                      </Boton>
                    </div>
                  </>
                )}

                {planDetalle.data && !planDetalle.isLoading && (
                  <MapaCorrelativas
                    plan={planDetalle.data.body}
                    items={resultado.items}
                  />
                )}
              </>
            )}
          </div>

          <div className="flex flex-wrap justify-end gap-3">
            <Boton variant="secundario" onClick={() => navigate('/')}>
              Volver
            </Boton>
            <Boton onClick={descargarPdf} disabled={descargando || !resultado}>
              <IconoImpresora className="h-4 w-4" />
              {descargando ? 'Generando…' : 'Descargar PDF'}
            </Boton>
          </div>

          {errorPdf && (
            <Banner variant="warn" className="banner-entrada" icono={<IconoInfo />}>
              {errorPdf}
            </Banner>
          )}
        </div>
      )}
    </div>
  );
}
