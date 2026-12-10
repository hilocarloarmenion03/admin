import LiveAccountForm from "./live-account-form";
import Link from "./account-report-link";
import { ArrowLeft, ArrowUpRight, ChevronDown, SlidersHorizontal, Table2 } from "lucide-react";
import styles from "./staff-account-analysis.module.css";
import {
  buildStaffCube, depth, drillDown, drillUp, levels, manilaYear, parseStaffView, periodsInYear,
  roleOptions, staffReportUrl, type StaffCell, type StaffReportParams,
} from "@/lib/reporting/staff-account-model";

const numbers = new Intl.NumberFormat("en-PH");
const dates = new Intl.DateTimeFormat("en-PH", { month: "short", year: "numeric", timeZone: "UTC" });
const checked = new Intl.DateTimeFormat("en-PH", { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Manila" });
const labelTime = (key: string) => depth(key) === 3 ? dates.format(new Date(key + "-01T00:00:00Z")) :
  depth(key) === 2 ? key.slice(5) + " " + key.slice(0, 4) : key;
const roleName = (role: string) => roleOptions.find(([code]) => code === role)?.[1] ?? role;

export default function StaffAccountAnalysis({ path, params, report }: {
  path: "/admin/accounts" | "/executive/accounts";
  params: StaffReportParams;
  report: { cells: StaffCell[]; checkedAt: string } | null;
}) {
  const view = parseStaffView(params);
  const year = Number(manilaYear(new Date()));
  const scopeYear = (view.period || view.focus).slice(0, 4) || String(year);
  const { quarters, months } = periodsInYear(scopeYear);
  const otherYears = [...new Set([...(report?.cells ?? []).map(cell => Number(cell.month.slice(0, 4))), Number(scopeYear)])]
    .filter(value => value !== year && value !== year - 1).sort((a, b) => b - a);
  const matrix = report && buildStaffCube(report.cells, view);
  const up = drillUp(view);
  const timeRows = view.layout === "time-rows";
  const groupName = timeRows ? "Assignments by date" : "Assignments by role";
  const scope = [view.role ? roleName(view.role) : "All roles", view.period ? labelTime(view.period) : "All dates", view.focus ? labelTime(view.focus) : ""].filter(Boolean);
  const viewUrl = (layout: typeof view.layout) => staffReportUrl(path, { ...view, layout });
  const heading = (member: string) => {
    const target = drillDown(view, member);
    return target ? <Link href={staffReportUrl(path, target)} prefetch={false} aria-label={"Drill into " + labelTime(member)}>
      {labelTime(member)} <ArrowUpRight size={15} aria-hidden="true"/>
    </Link> : labelTime(member);
  };
  const roleCounts = (matrix?.roles ?? []).map(role => ({ role, count: matrix?.roleTotals.get(role) ?? 0 }));
  const groups = !matrix ? [] : timeRows ? matrix.periods.map(period => ({
    key: period, label: heading(period), total: matrix.periodTotals.get(period) ?? 0,
    detail: matrix.roles.map(role => ({ key: role, label: roleName(role), count: matrix.counts.get(period + ":" + role) ?? 0 })),
  })) : matrix.roles.map(role => ({
    key: role, label: roleName(role), total: matrix.roleTotals.get(role) ?? 0,
    detail: matrix.periods.map(period => ({ key: period, label: heading(period), count: matrix.counts.get(period + ":" + role) ?? 0 })),
  }));
  const scale = Math.max(1, ...groups.map(group => group.total));
  return <main className={styles.report} id="account-analysis">
    <header className={styles.intro}>
      <h1>{path.startsWith("/executive") ? "HQ accounts" : "Staff access"}</h1>
      <p>See which roles HQ staff hold and when they were assigned.</p>
    </header>
    <div className={styles.board}>
      <section className={styles.overview} aria-labelledby="staff-account-heading">
        <h2 id="staff-account-heading">Current role assignments</h2>
        <p className={styles.total}>{matrix ? numbers.format(matrix.total) : "—"}</p>
        <p className={styles.scope}>{scope.join(" · ")}</p>
        {matrix && <div className={styles.roleMix}>
          {matrix.total > 0 && <div className={styles.segments} aria-hidden="true">{roleCounts.filter(item=>item.count>0).map(item=>
            <span key={item.role} data-role={item.role} style={{ flexGrow: item.count }}/>
          )}</div>}
          <dl>{roleCounts.map(item=><div key={item.role}>
            <dt><span data-role={item.role} aria-hidden="true"/>{roleName(item.role)}</dt>
            <dd>{numbers.format(item.count)}</dd>
          </div>)}</dl>
        </div>}
      </section>
      <section className={styles.explore} aria-labelledby="staff-breakdown-heading">
        <header className={styles.toolbar}>
          <h2 id="staff-breakdown-heading">{groupName}</h2>
          <nav className={styles.switcher} aria-label="Browse account assignments">
            <Link href={viewUrl("time-rows")} aria-current={timeRows ? "true" : undefined}>By date</Link>
            <Link href={viewUrl("role-rows")} aria-current={timeRows ? undefined : "true"}>By role</Link>
          </nav>
          <details className={styles.filters}>
            <summary><SlidersHorizontal size={16} aria-hidden="true"/> Filters <ChevronDown size={14} aria-hidden="true"/></summary>
            <LiveAccountForm action={path + "#account-analysis"} className={styles.form} selection={{
              focus:view.focus, layout:view.layout, previousPeriod:view.period, role:view.role, period:view.period, level:view.level,
            }}>
              <input type="hidden" name="layout" value={view.layout}/>
              <input type="hidden" name="focus" value={view.focus}/>
              <input type="hidden" name="previousPeriod" value={view.period}/>
              <label>Staff role<select name="role" defaultValue={view.role}>
          <option value="">All staff roles</option>
          {roleOptions.map(([role, label]) => <option key={role} value={role}>{label}</option>)}
              </select></label>
              <label>Date range<select name="period" defaultValue={view.period}>
          <option value="">All time</option>
          <option value={year}>This year ({year})</option>
          <option value={year - 1}>Last year ({year - 1})</option>
          {otherYears.length > 0 && <optgroup label="Other years">{otherYears.map(value => <option key={value} value={value}>{value}</option>)}</optgroup>}
          <optgroup label={scopeYear + " quarters"}>{quarters.map(value => <option key={value} value={value}>{labelTime(value)}</option>)}</optgroup>
          <optgroup label={scopeYear + " months"}>{months.map(value => <option key={value} value={value}>{labelTime(value)}</option>)}</optgroup>
              </select></label>
              <label>Group dates by<select name="level" defaultValue={view.level}>
          {levels.map(level => <option key={level} value={level}>{level[0].toUpperCase() + level.slice(1)}</option>)}
              </select></label>
            </LiveAccountForm>
            <div className={styles.filterActions}>
              <Link href={staffReportUrl(path, { ...view, period: String(year), focus: "", level: "month" })}>This year by month</Link>
              <Link href={path + "#account-analysis"}>Reset filters</Link>
            </div>
          </details>
        </header>
        <nav className={styles.period} aria-label="Date hierarchy">
          {up && <Link href={staffReportUrl(path, up)} prefetch={false}><ArrowLeft size={15} aria-hidden="true"/> {up.level === "year" ? "Years" : "Quarters"}</Link>}
          <span>{view.focus ? labelTime(view.focus) + " · " : ""}{view.level[0].toUpperCase() + view.level.slice(1)} view</span>
          {view.focus && <Link href={staffReportUrl(path, { ...view, focus: "" })}>Clear focus</Link>}
        </nav>
        {!matrix ? <p className={styles.empty} role="alert">Staff account counts are unavailable. <Link href={staffReportUrl(path, view)}>Retry</Link>.</p>
          : matrix.total === 0 ? <p className={styles.empty}>No role assignments match these filters.</p> : null}
        {groups.length > 0 && <ul className={styles.groups}>
          {groups.map(group=><li key={group.key} className={styles.group}>
            <div className={styles.groupHeading}><h3>{group.label}</h3><strong>{numbers.format(group.total)}</strong></div>
            <div className={styles.bar} aria-hidden="true"><span style={{ width: (100 * group.total / scale) + "%" }}/></div>
            {group.detail.length > 0 && <details className={styles.groupDetail}>
              <summary>{timeRows ? "Roles in this period" : "Assignments by date"} <ChevronDown size={14} aria-hidden="true"/></summary>
              <dl>{group.detail.map(item=><div key={item.key}>
                <dt>{item.label}</dt><dd>{numbers.format(item.count)}</dd>
              </div>)}</dl>
            </details>}
          </li>)}
        </ul>}
        {matrix && matrix.periods.length > 0 && <details className={styles.sheet}>
          <summary><Table2 size={16} aria-hidden="true"/> Comparison table <ChevronDown size={14} aria-hidden="true"/></summary>
      <div className="hq-report-table-wrap" role="region" aria-label="Staff account comparison" tabIndex={0}><table aria-label={timeRows ? "Account dates by staff role" : "Staff roles by account date"}>
        <thead><tr><th scope="col">{timeRows ? "Staff record date" : "Staff role"}</th>
          {timeRows ? matrix.roles.map(role => <th key={role} scope="col">{roleName(role)}</th>) :
            matrix.periods.map(period => <th key={period} scope="col">{heading(period)}</th>)}<th scope="col">Total</th>
        </tr></thead>
        <tbody>{timeRows ? matrix.periods.map(period => <tr key={period}><th scope="row">{heading(period)}</th>
          {matrix.roles.map(role => <td key={role}>{numbers.format(matrix.counts.get(period + ":" + role) ?? 0)}</td>)}
          <td>{numbers.format(matrix.periodTotals.get(period) ?? 0)}</td></tr>) :
          matrix.roles.map(role => <tr key={role}><th scope="row">{roleName(role)}</th>
            {matrix.periods.map(period => <td key={period}>{numbers.format(matrix.counts.get(period + ":" + role) ?? 0)}</td>)}
            <td>{numbers.format(matrix.roleTotals.get(role) ?? 0)}</td></tr>)}</tbody>
        <tfoot><tr><th scope="row">Total</th>
          {timeRows ? matrix.roles.map(role => <td key={role}>{numbers.format(matrix.roleTotals.get(role) ?? 0)}</td>) :
            matrix.periods.map(period => <td key={period}>{numbers.format(matrix.periodTotals.get(period) ?? 0)}</td>)}
          <td>{numbers.format(matrix.total)}</td></tr></tfoot>
      </table></div></details>}
      </section>
    </div>
    <footer className={styles.notes}>
      <p>Dates reflect when each current role was assigned, in Philippine time. Figures are shown as totals.</p>
      {report && <p>Checked <time dateTime={report.checkedAt}>{checked.format(new Date(report.checkedAt))} PHT</time></p>}
    </footer>
  </main>;
}
