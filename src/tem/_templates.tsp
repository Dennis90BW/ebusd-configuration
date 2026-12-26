import "@ebusd/ebus-typespec";
import "../_templates.tsp";
using Ebus;
using Ebus.Num;
using Ebus.Dtm;
using Ebus.Str;
using Ebus.Contrib;

namespace Tem;
alias MF = 0x10; // Ebus.Id.Values_manufacturers.TEM
// Bartl TEM

// Templates for the TEM heat pump manager (see the protocol description in 15.22090.tsp).
//
// Every parameter answers with the same layout:
//   header  tem_p (parameter number), type, unit
//   limits  max, min
//   value
// Limits and value are 2 bytes each. One byte parameters use the low byte only, the high
// byte of min then holds the step (0x00 = 1, 0x01 = 0.5, 0x09 = 0.1).
//
// Naming:
//   limits<T>, limits1<T>       header with 2 byte or 1 byte limits of type T
//   read<Value>, write<Value>   complete bodies of the read and write messages of a
//                               parameter, used as "model X is readTemp10;"
//   <quantity><divisor>         value scalars, e.g. temp10 = °C with divisor 10, temp10K = K,
//                               with suffix _sch/_uch for one signed/unsigned byte

// ---------------------------------------------------------------- header and limits

/** Data type */
@values(Values_type)
scalar type extends UCH;

/** Unit */
@values(Values_unit)
scalar unit extends UCH;

/** Parameter number, type and unit */
model header {
  tem_p: TEM_P;
  type: type;
  unit: unit;
}

/** Header with 2 byte limits */
model limits<T> {
  ...header;

  /** Maximum */
  max: T;

  /** Minimum */
  min: T;
}

/** Header with 1 byte limits, the high byte of min holds the step */
model limits1<T> {
  ...header;

  /** Maximum */
  max: T;

  @maxLength(1) max_high: IGN;

  /** Minimum */
  min: T;

  @maxLength(1) step: IGN;
}

/** Header of a counter, limits are 1 byte each */
model limitsCounter {
  ...header;

  /** Maximum */
  max: UCH;

  /** Minimum */
  min: UCH;
}

/** Type of a parameter */
enum Values_type {
  none: 0x00,
  signed: 0x01,
  on_off: 0x02,
  number: 0x04,
  selection: 0x09,
  decimal_1: 0x0d,
  decimal_2: 0x0e,
  counter: 0x1d,
  time_program: 0x1e,
  limit: 0x40,
  limit_decimal_1: 0x4d,
  setpoint: 0x80,
  setpoint_decimal_1: 0x8d,
  range: 0xc0,
  range_signed: 0xc1,
}

/** Unit of a parameter */
enum Values_unit {
  none: 0x00,
  °C: 0x02,
  K: 0x04,
  V: 0x06,
  `%`: 0x08,
  h: 0x0a,
  min: 0x0c,
  kW: 0x10,
  kWh: 0x12,
  `K/min`: 0x1c,
  code: 0x22,
  d: 0x26,
  date: 0x28,
  `hh:mm`: 0x2a,
  `l/min`: 0x34,
  `K/d`: 0x38,
  MWh: 0x3c,
  per_pulse: 0x44,
}

// ---------------------------------------------------------------- value scalars, 2 bytes

/** Status */
scalar status extends UIN;

/** Number (divisor 10) */
@divisor(10)
scalar num10 extends SIN;

/** Temperature (divisor 10) */
@unit("°C")
@divisor(10)
scalar temp10 extends SIN;

/** Temperature difference (divisor 10) */
@unit("K")
@divisor(10)
scalar temp10K extends SIN;

/** Date as days since 31.12.1899 (1 = 01.01.1900), DAY would show it one day late */
@unit("d")
scalar temdate extends UIN;

// ---------------------------------------------------------------- value scalars, 1 byte

/** Temperature in one signed byte */
@unit("°C")
scalar temp1_sch extends SCH;

/** Temperature (divisor 2) in one signed byte */
@unit("°C")
@divisor(2)
scalar temp2_sch extends SCH;

/** Temperature difference (divisor 10) in one signed byte */
@unit("K")
@divisor(10)
scalar temp10K_sch extends SCH;

/** Temperature (divisor 2) in one unsigned byte */
@unit("°C")
@divisor(2)
scalar temp2_uch extends UCH;

/** Temperature difference (divisor 2) in one unsigned byte */
@unit("K")
@divisor(2)
scalar temp2K_uch extends UCH;

/** Temperature difference (divisor 10) in one unsigned byte */
@unit("K")
@divisor(10)
scalar temp10K_uch extends UCH;

/** Minutes (divisor 2) in one unsigned byte */
@unit("min")
@divisor(2)
scalar mins2_uch extends UCH;

/** Minutes (divisor 10) in one unsigned byte */
@unit("min")
@divisor(10)
scalar mins10_uch extends UCH;

/** Hours (divisor 2) in one unsigned byte */
@unit("h")
@divisor(2)
scalar hours2_uch extends UCH;

/** Hours (divisor 10) in one unsigned byte */
@unit("h")
@divisor(10)
scalar hours10_uch extends UCH;

/** Days (divisor 10) in one unsigned byte */
@unit("d")
@divisor(10)
scalar days10_uch extends UCH;

/** Flow rate (divisor 10) in one unsigned byte */
@unit("l/min")
@divisor(10)
scalar flow10_uch extends UCH;

/** Gradient (divisor 10) in one unsigned byte */
@unit("K/min")
@divisor(10)
scalar gradient10_uch extends UCH;

// ---------------------------------------------------------------- composite values

/** Minutes of an operating hours counter (one HCD byte, 0 - 59) */
@unit("min")
scalar hcd_minutes extends UCH;

/** Operating hours */
@unit("h")
scalar hcd_hours extends HCD3;

/** Operating hours counter: hours and minutes */
model hours_minutes {
  /** Minutes */
  minutes: hcd_minutes;

  /** Operating hours */
  hours: hcd_hours;
}

/** Time program: assignment of the days and up to 7 day programs */
model schedule {
  /** Number of different day programs - 1 */
  programs: UCH;

  /** Number of day blocks (groups of more than one day) */
  blocks: UCH;

  /** Day program Monday */
  mo: UCH;

  /** Day program Tuesday */
  tu: UCH;

  /** Day program Wednesday */
  we: UCH;

  /** Day program Thursday */
  th: UCH;

  /** Day program Friday */
  fr: UCH;

  /** Day program Saturday */
  sa: UCH;

  /** Day program Sunday */
  su: UCH;

  @maxLength(1) ign: IGN;

  /** Day program 0 (1 bit = 15 min from 00:00) */
  @maxLength(12) program0: HEX;

  /** Day program 1 (1 bit = 15 min from 00:00) */
  @maxLength(12) program1: HEX;

  /** Day program 2 (1 bit = 15 min from 00:00) */
  @maxLength(12) program2: HEX;

  /** Day program 3 (1 bit = 15 min from 00:00) */
  @maxLength(12) program3: HEX;

  /** Day program 4 (1 bit = 15 min from 00:00) */
  @maxLength(12) program4: HEX;

  /** Day program 5 (1 bit = 15 min from 00:00) */
  @maxLength(12) program5: HEX;

  /** Day program 6 (1 bit = 15 min from 00:00) */
  @maxLength(12) program6: HEX;
}

/** Holiday period */
model holiday {
  /** Start */
  start: temdate;

  /** End */
  end: temdate;

  @maxLength(6) ign: IGN;
}

/** Holiday periods 1..3 */
model holidays {
  /** Start of period 1 */
  start1: temdate;

  /** End of period 1 */
  end1: temdate;

  @maxLength(6) ign1: IGN;

  /** Start of period 2 */
  start2: temdate;

  /** End of period 2 */
  end2: temdate;

  @maxLength(6) ign2: IGN;

  /** Start of period 3 */
  start3: temdate;

  /** End of period 3 */
  end3: temdate;

  @maxLength(6) ign3: IGN;
}

// ---------------------------------------------------------------- message bodies
// Read messages carry header and limits before the value, write messages only the value.
// Generic templates lose unit and divisor when used with "is", therefore one model per type.

/** Status or selection */
model readStatus {
  ...limits<SIN>;
  value: status;
}

/** Status or selection */
model writeStatus {
  value: status;
}

/** Unsigned number */
model readNumber {
  ...limits<SIN>;
  value: UIN;
}

/** Number in one signed byte */
model readNumber1 {
  ...limits1<SCH>;
  value: SCH;
  @maxLength(1) ign: IGN;
}

/** Number in one signed byte */
model writeNumber1 {
  value: SCH;
  @maxLength(1) ign: IGN;
}

/** Temperature (divisor 10) */
model readTemp10 {
  ...limits<temp10>;
  value: temp10;
}

/** Temperature (divisor 10) */
model writeTemp10 {
  value: temp10;
}

/** Temperature difference (divisor 10) */
model writeTemp10K {
  value: temp10K;
}

/** Percentage */
model readPercent {
  ...limits<SIN>;

  @unit("%")
  value: UIN;
}

/** Minutes */
model readMinutes {
  ...limits<SIN>;

  @unit("min")
  value: UIN;
}

/** Minutes (divisor 10) */
model writeMinutes10 {
  @unit("min")
  @divisor(10)
  value: UIN;
}

/** Power (divisor 10) */
model readPower10 {
  ...limits<num10>;

  @unit("kW")
  @divisor(10)
  value: SIN;
}

/** Power (divisor 10) */
model writePower10 {
  @unit("kW")
  @divisor(10)
  value: SIN;
}

/** Voltage (divisor 10) */
model readVoltage10 {
  ...limits<num10>;

  @unit("V")
  @divisor(10)
  value: SIN;
}

/** Energy kWh part (divisor 10) */
model readEnergyKwh10 {
  ...limits<SIN>;

  @unit("kWh")
  @divisor(10)
  value: SIN;
}

/** Energy MWh part */
model readEnergyMwh {
  ...limits<SIN>;

  @unit("MWh")
  value: UIN;
}

/** Flow rate (divisor 10) */
model readFlow10 {
  ...limits<SIN>;

  @unit("l/min")
  @divisor(10)
  value: UIN;
}

/** Flow rate (divisor 10) */
model writeFlow10 {
  @unit("l/min")
  @divisor(10)
  value: UIN;
}

/** Time program part with 10 bytes */
model writePart10 {
  @maxLength(10) value: HEX;
}

/** Last time program part with 4 bytes */
model writePart4 {
  @maxLength(4) value: HEX;
}

/** Fault codes (from the TEM SE 6024 WPC installer manual, chapter 5.21) */
enum Values_faultCode {
  none: 0,
  source_pressure: 1,
  source_frost_protection: 2,
  source_pump_motor_protection: 3,
  low_pressure: 4,
  high_pressure: 5,
  heat_generator_flow_sensor_6: 6,
  condenser_frost_protection: 8,
  defrost: 9,
  compressor_motor_protection: 10,
  phase_monitoring: 11,
  hot_water_frost_protection: 15,
  hot_gas: 16,
  exhaust_gas_pressure: 17,
  low_pressure_sensor: 18,
  high_pressure_sensor: 19,
  flow_rate: 20,
  pressure_switch: 22,
  bus_heat_generator_1: 30,
  bus_heat_generator_2: 31,
  bus_heat_generator_3: 32,
  bus_heat_generator_4: 33,
  bus_heat_generator_5: 34,
  bus_heat_generator_6: 35,
  bus_heat_generator_7: 36,
  bus_heat_generator_8: 37,
  bus_remote_control: 42,
  flow_temp_deviation_1: 50,
  flow_temp_deviation_2: 51,
  hot_water_temp_deviation: 52,
  no_heat_generator_flow: 87,
  heat_generator_1: 90,
  heat_generator_2: 91,
  heat_generator_3: 92,
  heat_generator_4: 93,
  heat_generator_5: 94,
  heat_generator_6: 95,
  heat_generator_7: 96,
  heat_generator_8: 97,
  external_heat_pump: 104,
  external_heat_generator: 105,
  heat_generator_flow_sensor: 114,
  hot_water_sensor: 115,
  outside_sensor: 116,
  heating_flow_sensor: 117,
  system_sensor: 118,
  buffer_off_sensor: 120,
  room_sensor: 122,
  heat_generator_return_sensor: 124,
  source_flow_sensor: 129,
  source_return_sensor: 130,
  suction_gas_sensor: 131,
  evaporator_sensor: 132,
  condenser_sensor: 133,
  hot_gas_sensor: 134,
  evaporator_sensor_water: 135,
  free_cooling_flow_sensor: 136,
  heat_generator_flow_rate_sensor: 150,
}

/** Entry of the fault history 02-090 */
model faultEntry {
  /** Fault source (1 = heat pump) */
  source: UCH;

  /** Fault code */
  @values(Values_faultCode)
  code: UCH;

  /** Fault date */
  date: temdate;

  /** Fault time as minutes since Monday 00:00 */
  @unit("min")
  weekminutes: UIN;

  /** Heat pump state at the fault, see 02-053 */
  state: UCH;

  /** TA: outside temperature */
  ta: temp10;

  /** THV 2: heating circuit 2 flow temperature */
  thv2: temp10;

  /** TPO: buffer top temperature */
  tpo: temp10;

  /** TB: hot water temperature */
  tb: temp10;

  /** TWV 1: heat pump flow temperature */
  twv1: temp10;

  /** TWR 1: heat pump return temperature */
  twr1: temp10;

  /** TWE: heat source inlet temperature */
  twe: temp10;

  /** TWA: heat source outlet temperature */
  twa: temp10;

  /** TPV: passive cooling flow temperature */
  tpv: temp10;

  /** TVD: evaporator temperature */
  tvd: temp10;

  /** TSG: suction gas temperature */
  tsg: temp10;

  /** THG: hot gas temperature */
  thg: temp10;

  /** SW: analog setpoint input */
  sw: temp10;

  /** PND: suction gas pressure */
  @unit("bar")
  pnd: num10;

  /** PHD: hot gas pressure */
  @unit("bar")
  phd: num10;

  /** TKA: condenser outlet temperature */
  tka: temp10;

  /** low byte of TVD WW, the high byte is not part of the four blocks */
  @maxLength(1) ign: IGN;
}
